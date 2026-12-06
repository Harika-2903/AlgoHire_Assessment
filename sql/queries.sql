-- Part 5: SQL Data Verification (PostgreSQL)


   /*1. REQUIRED QUERIES*/
  
-- Query 1: Every room with confirmed booking count and total booked value
-- Explanation: Displays every room, the number of confirmed bookings, and their total booking value. Rooms without confirmed bookings show 0.
SELECT
    r.id,
    r.room_number,
    r.room_type,
    COUNT(b.id) FILTER (WHERE LOWER(b.status) = 'confirmed') AS confirmed_booking_count,
    COALESCE(SUM(b.totalprice) FILTER (WHERE LOWER(b.status) = 'confirmed'), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b ON b.room_id = r.id
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- Query 2: Guests with more than one booking
-- Explanation: Uses GROUP BY and HAVING to identify guests who have made more than one booking.
SELECT
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;

-- Query 3: Rooms free from March 12 to the morning of March 14, 2026
-- Explanation: Finds rooms with no overlapping confirmed booking during the requested period. A checkout on March 14 does not block the room on March 14.
SELECT r.id, r.room_number, r.room_type
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
      AND b.checkout > b.checkin
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- Query 4: Nights booked per room in March 2026
-- Explanation: Calculates the number of confirmed booking nights falling within March 2026, including bookings that start before or end after March.
SELECT
    r.id,
    r.room_number,
    COALESCE(SUM(
        GREATEST(
            0,
            LEAST(b.checkout, DATE '2026-04-01') - GREATEST(b.checkin, DATE '2026-03-01')
        )
    ), 0) AS march_booked_nights
FROM rooms r
LEFT JOIN bookings b
    ON b.room_id = r.id
   AND LOWER(b.status) = 'confirmed'
   AND b.checkout > b.checkin
   AND b.checkin < DATE '2026-04-01'
   AND b.checkout > DATE '2026-03-01'
GROUP BY r.id, r.room_number
ORDER BY r.id;


/* 2. DATA AUDIT
   Each audit query returns the problematic rows for that rule.
*/

-- A1: Duplicate room numbers; room_number should be UNIQUE.
SELECT room_number, COUNT(*) AS occurrences, ARRAY_AGG(id ORDER BY id) AS room_ids
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;
-- OUTPUT
"room_number"	"occurrences"	"room_ids"
"101"	2	{1,6}
-- Possible application bug: The room creation form/API does not check whether a room number already exists.
-- Prevention: UNIQUE(room_number)


-- A2: Rooms with missing or non-positive nightly prices; price_per_night should be NOT NULL and CHECK (price_per_night > 0).
SELECT id, room_number, room_type, price_per_night
FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0
ORDER BY id;
-- OUTPUT
"id"	"room_number"	"room_type"	"price_per_night"
5	"202"	"Suite"	
7	"203"	"Single"	0
-- Possible application bug: Room creation/editing allows a missing or zero nightly price.
-- Prevention: NOT NULL and CHECK (price_per_night > 0).


-- A3: Duplicate guest email addresses ignoring case; store normalized email and enforce a UNIQUE index on LOWER(email).
SELECT LOWER(email) AS normalized_email, COUNT(*) AS occurrences,
       ARRAY_AGG(id ORDER BY id) AS guest_ids
FROM guests
WHERE email IS NOT NULL
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;
-- OUTPUT
"normalized_email"	"occurrences"	"guest_ids"
"rahul.verma@example.com"	2	{1,4}
-- Possible application bug: Email uniqueness is checked without ignoring uppercase/lowercase differences.
-- Prevention: CREATE UNIQUE INDEX ON guests (LOWER(email))

-- A4: Invalid email formats; validate at the application boundary and add a suitable database CHECK if the schema requires it.
SELECT id, email
FROM guests
WHERE email IS NULL
   OR email !~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'
ORDER BY id;
-- OUTPUT
"id"	"email"
5	"fatima.khanexample.com"
-- Possible application bug: The guest registration process accepts an email without proper format validation.
-- Prevention: Application-level email validation and a suitable database CHECK constraint.

-- A5: Missing guest phone numbers; if phone is mandatory, enforce NOT NULL and a format/length CHECK.
SELECT id, firstname, lastname, phone
FROM guests
WHERE phone IS NULL OR BTRIM(phone) = ''
ORDER BY id;
-- OUTPUT
"id"	"firstname"	"lastname"	"phone"
3	"Arjun"	"Mehta"	
-- Possible application bug: The guest registration process accepts an email without proper format validation.
-- Prevention: Application-level email validation and a suitable database CHECK constraint.


-- A6: Bookings with invalid date ranges; enforce CHECK (checkout > checkin).
SELECT id, room_id, guest_id, checkin, checkout, status
FROM bookings
WHERE checkout <= checkin
ORDER BY id;
-- OUTPUT
"id"	"room_id"	"guest_id"	"checkin"	"checkout"	"status"
3	2	3	"2026-03-05"	"2026-03-03"	"confirmed"
4	3	4	"2026-03-20"	"2026-03-20"	"confirmed"
-- Possible application bug: Booking validation does not prevent checkout dates earlier than or equal to check-in dates.
-- Prevention: CHECK (checkout > checkin)


-- A7: Bookings referencing rooms that do not exist; enforce bookings.room_id REFERENCES rooms(id).
SELECT b.id, b.room_id, b.guest_id
FROM bookings b
LEFT JOIN rooms r ON r.id = b.room_id
WHERE r.id IS NULL
ORDER BY b.id;
-- OUTPUT
"id"	"room_id"	"guest_id"
6	9	7
-- Possible application bug: The application may allow bookings to be created using invalid room IDs without checking whether the room exists.
-- Prevention: FOREIGN KEY (room_id) REFERENCES rooms(id)


-- A8: Bookings referencing guests that do not exist; enforce bookings.guest_id REFERENCES guests(id).
SELECT b.id, b.room_id, b.guest_id
FROM bookings b
LEFT JOIN guests g ON g.id = b.guest_id
WHERE g.id IS NULL
ORDER BY b.id;
-- OUTPUT
"id"	"room_id"	"guest_id"
7	2	42
-- Possible application bug: The booking process does not validate whether the guest exists before saving the booking.
-- Prevention: FOREIGN KEY (guest_id) REFERENCES guests(id)


-- A9: Overlapping confirmed bookings for the same room; enforce overlap prevention transactionally (e.g. PostgreSQL EXCLUDE constraint on a daterange).
SELECT
    b1.room_id,
    b1.id AS booking_1,
    b2.id AS booking_2,
    b1.checkin AS booking_1_checkin,
    b1.checkout AS booking_1_checkout,
    b2.checkin AS booking_2_checkin,
    b2.checkout AS booking_2_checkout
FROM bookings b1
JOIN bookings b2
  ON b1.room_id = b2.room_id
 AND b1.id < b2.id
 AND b1.checkin < b2.checkout
 AND b2.checkin < b1.checkout
WHERE LOWER(b1.status) = 'confirmed'
  AND LOWER(b2.status) = 'confirmed'
  AND b1.checkout > b1.checkin
  AND b2.checkout > b2.checkin
ORDER BY b1.room_id, b1.id, b2.id;
-- OUTPUT
"room_id"	"booking_1"	"booking_2"	"booking_1_checkin"	"booking_1_checkout"	"booking_2_checkin"	"booking_2_checkout"
1	1	2	"2026-03-10"	"2026-03-14"	"2026-03-12"	"2026-03-15"
-- Possible application bug: The booking system does not check room availability before confirming a reservation.
-- Prevention: PostgreSQL exclusion constraint using daterange and EXCLUDE USING GIST, with cancelled bookings excluded


-- A11: Duplicate captured charges for the same booking with identical amount and timestamp; enforce payment idempotency with a unique transaction/idempotency key.
SELECT booking_id, amount, paid_at, COUNT(*) AS occurrences,
       ARRAY_AGG(id ORDER BY id) AS payment_ids
FROM payments
WHERE kind = 'charge' AND status = 'captured'
GROUP BY booking_id, amount, paid_at
HAVING COUNT(*) > 1;
-- OUTPUT
"booking_id"	"amount"	"paid_at"	"occurrences"	"payment_ids"
2	7500	"2026-02-03 11:31:00"	2	{2,3}
-- Possible application bug: Repeated payment requests are processed more than once without checking whether the original payment was already captured.
-- Prevention: A unique payment transaction ID or idempotency key.



/*
   3. API VALIDATION TEST EXAMPLES
*/

-- API test 1: Attempt to create a booking with checkout before checkin (same problem as A6).
-- POST /booking
-- Content-Type: application/json
-- {
--   "firstname": "Test",
--   "lastname": "Guest",
--   "totalprice": 8000,
--   "depositpaid": false,
--   "bookingdates": {
--     "checkin": "2026-03-05",
--     "checkout": "2026-03-03"
--   },
--   "additionalneeds": "Breakfast"
-- }
-- STATUS - 200
-- RESPONSE:
-- {
--  "bookingid": 5198,
--    "booking": {
--        "firstname": "Test",
--        "lastname": "Agent",
--        "totalprice": 150,
--        "depositpaid": true,
--        "bookingdates": {
--            "checkin": "2027-01-07",
--            "checkout": "2027-01-05"
--        },
--        "additionalneeds": "Breakfast"
--    }
--}
-- Reslut : The API accepted a booking with an invalid date range, indicating that it does not enforce the rule that checkout 
-- must be later than check-in. This could result in invalid booking records.


-- API test 2: Room with NULL or zero price (A2)
-- Method: POST
-- Header: Content-Type: application/json
-- {
--   "firstname": "Test",
--   "lastname": "Guest",
--   "totalprice": 0,
--   "depositpaid": false,
--   "bookingdates": {
--     "checkin": "2026-12-10",
--     "checkout": "2026-12-12"
--   },
--   "additionalneeds": "Breakfast"
-- }
-- STATUS - 200
-- RESPONSE:
-- {
--  "bookingid": 5198,
--    "booking": {
--        "firstname": "Test",
--        "lastname": "Agent",
--        "totalprice": 0,
--        "depositpaid": true,
--        "bookingdates": {
--            "checkin": "2026-12-10",
--            "checkout": "2026-12-12"
--        },
--        "additionalneeds": "Breakfast"
--    }
--}
-- Result : f the API accepts zero or negative booking prices, it indicates that price validation is not enforced at the API level. 
-- This could result in invalid financial records.

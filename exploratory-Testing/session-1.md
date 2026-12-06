## SESSION S1  
Charter: Explore the booking flow using boundary and state-based thinking to discover rule gaps in dates, data and availability.
Application: Shady Meadows B&B - Public Website
Environment: Windows 11, Chrome 159.0.8154.59, desktop, 05-12-2026, 14:10–15:00 IST
Testing Type: Exploratory Testing
Focus Area: Room browsing, availability, booking workflow, input validation and contact form.

## 1. Mission:
Explore the public-facing booking functionality of Shady Meadows B&B, focusing on date selection, room availability, booking validation and reservation workflows.
The objective of this session was to evaluate how the application handles different booking scenarios, particularly boundary conditions and overlapping reservations.
I focused on understanding whether the application correctly identifies unavailable dates, prevents duplicate or conflicting reservations, and provides appropriate feedback when users attempt to book rooms for invalid or unavailable date ranges.
The session also aimed to identify inconsistencies between the room availability calendar, availability search results and the actual booking process.

## 2. Testing Heuristics Used
- User Journey / Scenario-Based Testing
Approached the application from a guest's perspective and followed the room booking journey:
Browse available rooms.
Select a room.
Open the room calendar.
Identify unavailable dates.
Select check-in and check-out dates.
Check room availability.
Proceed with a reservation.
Observe the booking result.

- Boundary Value Analysis
Tested different booking date combinations to understand how the application handles date boundaries.
Scenarios included:
Past dates.
One-night stays.
Extended stays exceeding 60 nights.
Check-in and check-out on the same date.
Date ranges overlapping unavailable periods.

- State-Based Testing
Observed how the application behaves when room availability changes across different states.
Scenarios included:
Available room dates.
Dates marked as unavailable.
Selecting previously booked dates.
Searching for rooms using unavailable date ranges.
Attempting to complete a booking with overlapping dates.

## 3. Observations and Findings
- Observation 1: Date Selection – Past Dates
During booking exploration, I attempted to select past dates (01 December 2026 to 04 December 2026).
Actual Observation:
past dates are selectable and a booking is confirmed.
The application did not allow selection of these dates.
Finding: Past-date validation is working as expected.

- Observation 2: Date Selection – One-Night and Extended Stays
I experimented with different booking durations, including one-night stays and extended stays exceeding 60 nights.
Actual Observation:
One-night bookings were completed successfully.
Bookings exceeding 60 nights were also completed successfully.
Finding: The application accepts both short and extended booking durations without apparent restrictions.

- Observation 3: Same Check-in and Check-out Dates
Selected the same date for both check-in and check-out.
Actual Observation:
The application accepted the booking and displayed a successful confirmation.
Potential Issue: The application may not enforce a minimum one-night booking requirement. Further clarification of the expected booking rules is required.

- Observation 4: Overlapping Bookings
Attempted to book a room for dates that overlapped an existing unavailable period.
Actual Observation:
The application allowed the booking to complete successfully.
Potential Bug: The application appears to allow reservations that overlap unavailable periods.
Impact: This could result in double bookings, reservation conflicts, guest dissatisfaction and additional administrative work for the property owner.

- Observation 5: Partial Overlap with Unavailable Dates
Selected a booking date range that started before an unavailable period and ended within that period.
Actual Observation:
The booking page was unexpectedly dismissed.
Finding: The application did not provide clear feedback explaining why the booking could not proceed.
Further investigation is required to understand whether this behaviour is caused by frontend handling, availability validation or an API/backend response.

- Observation 6: Room Availability in Search Results
The room calendar displayed certain dates as unavailable. However, I entered the same booked check-in and check-out dates in the availability search on the room listing page and clicked Check Availability.
Actual Observation:
The already-booked room continued to appear in the search results.
Potential Bug: The availability search does not appear to reflect the unavailable dates displayed in the room calendar.
Impact: Guests may attempt to reserve rooms that are already occupied or unavailable, potentially resulting in conflicting reservations.

- Observation 7: Booking Form Validation
Experimented with invalid booking details, including:
Invalid email formats.
Blank last name.
Name values below the accepted length.
Phone numbers outside the permitted length.
Actual Observation:
The application displayed validation messages such as:
"must be a well-formed email address"
"size must be between 3 and 30"
"Lastname should not be blank"
"size must be between 11 and 21"
Finding: The booking form performs field-level validation and displays error messages for several invalid inputs.

- Observation 8: Contact form validation
I explored the contact form using invalid and incomplete values.
The application displayed validation messages including:
"Message must be between 20 and 2000 characters."
"must be a well-formed email address"
"Subject must be between 5 and 100 characters."
"Message may not be blank"
"Phone must be between 11 and 21 characters."
This confirmed that the contact form applies validation to multiple fields and provides feedback when the entered information is invalid.

- Observation 9: Error messages don't name the field. "size must be between 3 and 30" could mean first or last name, and the four booking-form errors appear as one merged list. The contact form says only "must be a well-formed email address". This is a UX finding.

## 4. Questions
Is room availability validated again at the time of final booking submission?
Are unavailable date blocks and confirmed reservations handled using the same availability validation logic?
Why does the availability search display rooms that have already been booked for the selected date range?
Should the application enforce a minimum one-night stay?
Is there a maximum permitted booking duration?
Why is the booking page dismissed when the selected date range partially overlaps an unavailable period?
Does refreshing the room calendar correctly reflect the latest booking information?
Does the backend prevent overlapping reservations even if the frontend allows the booking attempt?

## 5. Coverage and Areas Skipped
- Covered
Public room browsing and booking workflow.
Past-date selection and calendar restrictions.
One-night booking.
Extended booking exceeding 60 nights.
Same-day check-in and check-out.
Booking dates overlapping unavailable periods.
Partial overlap with unavailable dates.
Room calendar availability indicators.
Availability search results.
Booking form validation.
Price arithmetic is correct for 1, 2, 3, 4, 6 and 26 nights.
The contact form success message works and echoes the subject.
- Skip on purpose: security attacks and load

## 6. Session Conclusion
This exploratory session focused on evaluating the public booking journey, date validation and room availability functionality of the Shady Meadows B&B website.
The application handled past-date restrictions correctly and successfully processed both one-night and extended stays exceeding 60 nights.
However, several inconsistencies were observed in room availability handling. Rooms with dates marked as unavailable continued to appear in availability search results, and the application allowed a reservation to complete despite an overlap with an unavailable period.
Additionally, the booking page was unexpectedly dismissed when testing a partially overlapping date range.
The booking form also demonstrated field-level validation for invalid guest information.
The most significant risk identified during this session is the possibility of overlapping reservations, which could affect booking accuracy, guest experience and business operations.
# SESSION S3 – DevTools: Screen vs API
Charter: Explore the booking and rooms flow using the consistency heuristic (screen = API = stored data) to discover mismatches between what the UI shows and what the API sends and accepts.
Application: Shady Meadows B&B – Public Website and Admin Area (API layer: /ui-api/) 
Environment: Windows 11, Chrome 159.0.8154.59, desktop, 05-12-2026
Testing Type: Exploratory Testing (API inspection with Chrome DevTools, Network tab, Fetch/XHR).
Focus Area: Room listing and availability, booking creation (public and admin), contact form, admin login, room creation, booking report, messages, and comparison of UI behaviour with API requests and responses.

## 1. Mission

Inspect the API calls behind the public website and admin area, and compare what the screen shows with what the API sends and returns.
The objective was to find mismatches in data, validation, pricing, availability and booking state.

## 2. Testing Heuristics Used

- Consistency (screen = API = stored data): Compared UI values with request payloads, responses and the booking report.
- State-Based Testing: Followed a booking from creation to the Report, and a message from unread to read, checking the state at each step.
- Interoperability Testing: Checked that public bookings and contact messages reached the admin Report and Messages.
- Error Handling: Compared HTTP status codes, error bodies and UI messages for failed and successful requests.
- Boundary probing (light): One invalid value per field only (email, phone, message length). Edge values are planned for Postman.

## 3. Observations and Findings

- Observation 1: Room Listing and Room Details `GET /ui-api/room` and `GET /ui-api/room/1` both returned 200 OK. Each room has accessible, description, features, image, roomName, roomPrice, roomid and type. The public and admin pages call the same endpoint. Finding: One capture showed 2 rooms and a later admin capture showed 3. This is the shared data changing between captures, not a public-versus-admin mismatch.

- Observation 2: Availability Search `GET /ui-api/room?checkin=2026-12-05&checkout=2026-12-09` returned only room 102. A nearby Report capture showed another tester’s booking for room 101 on 5–6 Dec. Finding: The API correctly excluded the booked room. Session 1 Observation 6 (booked rooms still appearing in search) must be re-verified in the UI using these exact dates.

- Observation 3: Public Booking – Request and Response `POST /ui-api/booking` returned 201 Created. The request payload carried roomid, firstname, lastname, depositpaid, bookingdates (checkin 2026-12-10, checkout 2026-12-12), email and phone. The response returned bookingid, bookingdates, names, depositpaid and roomid. 
Finding: No total price appears in the request or the response, so the total shown on screen (nightly rate plus £25 cleaning and £15 service) appears to be calculated only in the UI. Email and phone are sent, but the response does not confirm they are stored.

- Observation 4: Booking Validation (Negative Cases) An invalid email returned 400 with `{"errors":["must be a well-formed email address"]}`. A short phone number returned 400 with `{"errors":["size must be between 11 and 21"]}`. 
Finding: The server validates input, so validation is not UI-only. Potential UX issue (S3-B01): the messages do not say which field failed.

- Observation 5: Contact Form `POST /ui-api/message` returned 200 with `{"success":true}`. The payload used name, email, phone, subject and description (the UI calls this field “Message”). A message under 20 characters returned 400 with a bare array: `["Message must be between 20 and 2000 characters."]`. 
Finding: Potential inconsistency (S3-B02): booking errors use `{"errors":[...]}`, while message errors use a bare array. Field names are present in message errors but absent in booking errors.

- Observation 6: Admin Authentication `POST /ui-api/auth/login` returned 200 and a token. `POST /ui-api/auth/validate` and `GET /ui-api/message/count` also returned 200. Finding: Login works. How the token is sent on later requests (cookie or header) was not checked in this session.

- Observation 7: Admin Room Creation `POST /ui-api/room` returned 200 with `{"success":true}`. The payload contained roomName 104, type Single, accessible true, features WiFi and TV, roomPrice sent as the string "200", the placeholder description “Please enter a description for this room”, and an external image URL. Finding: The admin form fills in a placeholder description and an external image automatically. This likely explains the placeholder text and broken room images seen on the public site for rooms created in admin (Sessions 1 and 2). Whether Room 104 appears publicly still needs verification.

- Observation 8: Admin Booking – Past Date Accepted A booking created from the admin Report (room 101, 3–5 Dec 2026, bookingid 7) returned 201 Created while the date was 5 Dec 2026. 
Potential Bug (S3-B03): The server accepts a past check-in date. This supports Session 1 Observation 1 (past-date booking confirmed on the public site).

- Observation 9: Admin Booking – UI Says “Failed”, API Created It Booking “Test set”, room 101, 7–9 Dec 2026, Deposit paid false: the dialog showed “Failed to create booking”. The `POST /ui-api/booking` response, however, contained a booking (bookingid 6, same dates, roomid 1), and `GET /ui-api/report` then listed “Test set – Room: 101” from 2026-12-07 to 2026-12-09. 
Potential Bug (S3-B04): The UI reports failure although the booking was created and stored. This explains Session 2 Observation 3 (failure message while the calendar still marks the dates). Risk: the owner retries and creates duplicate bookings. The response status code and the Console warnings (the DevTools badge showed 4) still need to be recorded.

- Observation 10: Booking Report Consistency `GET /ui-api/report` returns title (“Guest – Room: roomName”), start and end. The admin booking (7) and the public booking (room 102, 10–12 Dec) both appeared with matching names, room and dates. The report showed room names (102), not IDs (2). Finding: Public-to-admin booking synchronisation worked in the captures made. 
Lead (S3-B05): one report row referred to “Room: 95627”, which did not appear in any room list I captured. It may be a booking for a room that was deleted, or for a room that never existed (orphaned data).

- Observation 11: Messages – Read Status and Unread Count `GET /ui-api/message/7` returned the message details, `PUT /ui-api/message/7/read` returned 200, and `GET /ui-api/message` listed ids with read flags. `GET /ui-api/message/count` returned `{"count":2}`, matching the two unread messages (ids 8 and 9) in the list. 
Finding: The count was consistent with the list. A before-and-after count around the read call was not captured. The message list has no date field, which explains why the admin list shows no date. Many messages are automatic “You have a new booking!” notifications.

- What Surprised Me: The admin screen showed “Failed to create booking” for a booking that had been created. The server accepted a booking with a past check-in date. The booking response contains no total price, so the price on screen appears to exist only in the UI. The report listed a booking for a room that was in none of my room lists.

## 4. Questions Raised During Testing

1. Is the total price calculated only in the frontend, and where is it stored, if anywhere?
2. Are email and phone stored for bookings made from the public site, and where can the owner see them?
3. What does the admin booking dialog send for email and phone, since the dialog has neither field but the API requires both?
4. Why does the admin UI show “Failed to create booking” when the API returns a booking? What status code did the call return?
5. Does the API allow bookings that overlap existing ones, as the public UI did in Session 1?
6. What does the report show for a booking whose room has been deleted (“Room: 95627”)?
7. Does a room created in admin (Room 104) appear in the public room list?
8. How is the admin token sent on protected requests (cookie or header), and what happens without it?
9. What do the 4 Console warnings or errors contain?

## 5. Coverage and Areas Skipped

Covered

- Room list, room details and availability API.
- Public booking: request, response and two negative cases.
- Contact form: success and one negative case.
- Admin login, validation and message count.
- Admin room creation.
- Admin booking, Report retrieval and booking-versus-report comparison.
- Messages: details, mark as read, list and unread count.

Skipped

- Authentication header or cookie details and unauthenticated access
- Response times and Console errors
- Lighthouse accessibility and performance run: not done in this session.
- Security attacks and load testing

## 6. Session Conclusion

The session compared screen behaviour with API requests and responses for rooms, availability, bookings, messages and admin actions. The room, availability and message APIs behaved consistently with the screens, and public-to-admin booking and message synchronisation worked in the captures made.

The most important finding is that the admin Report shows “Failed to create booking” although the booking is created and stored, which means the UI and API disagree about the outcome. The API also accepts past-dated bookings, the booking response carries no total price, and error responses are inconsistent in shape and in naming the failing field.

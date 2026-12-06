# SESSION S2
Charter: Exploring Booking Rules, Date Boundaries, and Room Availability in Admin Area
Application: Shady Meadows B&B - Admin Area
Environment: Windows 11, Chrome 159.0.8154.59, desktop, 05-12-2026, 14:10–15:00 IST
Testing Type: Exploratory Testing
Focus Area: Admin login and authentication, room management (CRUD operations), booking and report management, message handling, branding configuration, input validation, and admin-to-public website synchronisation.

## 1. Mission
Explore the admin pages using CRUD and interoperability thinking to identify potential synchronisation gaps, validation issues, and inconsistencies between the admin panel and the public-facing website.
The objective was to understand how administrative actions affect public-facing information and booking records, and whether the system provides appropriate feedback when operations succeed or fail.

## 2. Testing Heuristics Used
- CRUD Testing: Explored Create, Read, Update, and Delete operations across the admin modules.
- Interoperability Testing: Checked whether changes made in the admin panel were reflected on the public website and whether public-site submissions appeared in the admin panel.
- Boundary Value Analysis: Tested unusual and invalid values, including zero prices, duplicate room numbers, and empty fields.
- State-Based Testing: Observed changes in booking calendars, unread message counts, and booking records after different actions.
- Error Handling: Observed how the application responded to invalid inputs and failed operations.

## 3. Observations and Findings
- Observation 1: Login and Authentication
Entered incorrect login credentials. The application displayed the error message "Invalid credentials".
Entered the correct credentials, and login was successful.
Logged out of the admin panel. The application redirected to the public home page (Rooms).

- Observation 2: Rooms – CRUD and Public-Site Synchronisation
Attempted to create a room with a price of 0. The application displayed the validation message: "must be greater than or equal to 1".
Attempted to create a room using a room number that already existed. The room was successfully created without any error message or warning.
Checked the public home page to see whether the newly created room appeared. It was not displayed.
Attempted to delete the room created during testing. The deletion was successful when the availability is false only.
Observed that the room was deleted without displaying a confirmation pop-up.

Potential issues identified:
Duplicate room numbers are accepted without a warning or validation message.
A newly created admin room was not visible on the public home page.
Room deletion happens without a confirmation prompt.

- Observation 3: Reports – Booking Behaviour
Selected the dates 6 December to 8 December and attempted to book a room through the admin report area.
The application displayed "Failed to create booking".
Despite the failure message, the calendar displayed markings for the dates associated with the booking attempt.
Attempted to make an overlapping booking. The application displayed the same "Failed to create booking" error.
Attempted to submit a booking with an empty name. A warning message was displayed.
Attempted to book the same dates through the public website afterwards. The page displayed "This page couldn't load".

Potential issues identified:
The booking operation displays a failure message, but the calendar appears to reflect the attempted booking.
The public website could not load when attempting to book the same dates afterwards.

- Observation 4: Messages – Public-to-Admin Interoperability
Submitted a contact message through the public website.
Checked the admin Messages section. The submitted message was successfully displayed.
Observed that the unread message count decreased when messages were opened.
Messages submitted through the public website were successfully synchronised with the admin Messages section, and the unread count updated when messages were opened.

- Observation 5: Branding – Configuration Validation
Attempted to edit a branding field.
The application displayed the validation message: "Url should be a correct url format".
The branding update could not be completed.
The application rejected the entered value due to URL format validation.

- Observation 6: Cross-Module Verification
Cross-checked room prices and room details between the admin panel and the public website.
Verified the booking-related information against the reports.
The information checked appeared to be correct.
Observation: The cross-checked room details, prices, and booking-related information were consistent across the areas examined.

## 4.Questions Raised During Testing
Should the application prevent administrators from creating rooms with duplicate room numbers?
Why was the newly created room not visible on the public home page?
When a booking operation fails, why does the calendar still show the selected dates as marked?
Was the booking partially saved despite the failure message?
Why did the public website fail to load when attempting to book the same dates?
Should the application provide a confirmation prompt before deleting a room?
Is the branding URL validation rejecting an invalid value correctly, or is there an issue with valid URL handling?

## 5.Covered Areas 
Admin login and logout behaviour.
Room creation and deletion.
Duplicate room number validation.
Room visibility on the public website.
Admin booking attempts and overlapping booking behaviour.
Empty-name validation during booking.
Public-to-admin message synchronisation.
Unread message count behaviour.
Branding field validation.
Cross-checking room details, prices, and booking information.

## 6.Session Conclusion
The admin-area exploration covered authentication, room management, booking operations, messages, branding, and cross-module consistency.
The main areas requiring further investigation are duplicate room creation, room visibility after creation, booking failure with calendar updates, and the public website loading error.
The session also identified expected validation behaviour in login, room pricing, and empty-name handling, along with successful message synchronisation between the public website and the admin panel.
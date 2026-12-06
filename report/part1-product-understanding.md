# Part 1: Product Brief – Shady Meadows B&B

QA Engineer take-home assessment · Algohire Technologies

Product: automationintesting.online (public site and admin area) Environment used: Windows 11, Google Chrome, desktop, 05-12-2026

---

## 1. What the product is

Shady Meadows B&B is a single-property bed-and-breakfast booking site. The public side is a one-page site with Rooms, Booking, Amenities, Location and Contact sections. Guests pick dates, choose a room, enter their details and get an instant confirmation. The owner uses a separate admin area (Rooms, Report, Branding, Messages) to run the business.

What the owner can do in the admin area

The owner reaches the admin login from the Admin link in the site navigation and, once logged in, uses four pages:

- Rooms: see the list of rooms (number, type, accessible, price, features) and create a new room from the form at the bottom of the list by entering a room number, type, accessible flag and price and ticking its features. Each room row has a delete control.
- Report: a month calendar of bookings. The owner selects dates on the calendar and, in the dialog that opens, enters the guest’s name, chooses a room and sets Deposit paid, then presses Book to mark those dates as booked (occupied).
- Messages: the enquiries guests send through the contact form, listed by name and subject, with an unread count on the tab and a delete control on each row.
- Branding: Holds the business details shown on the public site, such as the name, address, phone number and email.  Edit branding details of the front page

## 2. Users and their goals

| User | Main goals | What they need from the product |
| --- | --- | --- |
| **Leisure guest** | Pick dates, see what is free, compare prices, book quickly | Accurate availability and price, clear errors, a booking that is really recorded |
| **Guest with specific needs** | Find a suitable room, check amenities, ask the owner a question (Ex. about parking, late check-in or cancellation) | Correct accessibility, capacity and amenity information, keyboard and screen-reader support, a contact route that works |
| **Owner / admin** | Keep rooms and prices current, see who is arriving, answer messages, maintain branding and contact details | Secure login, admin changes that show on the public site, no double bookings, no lost messages |

## 3. Core flows

3.1 Browse rooms (guest)

1. Open the home page and scroll to Rooms.
2. Read each room card: type, description, amenities (TV, WiFi, Radio, Safe), price per night.
3. Optionally enter Check In / Check Out and press Check Availability.
4. Press Book now to open the room page.

3.2 Book a room (guest)

1. On the room page, drag-select dates on the calendar (the calendar shows Selected and Unavailable days).
2. Press Reserve Now. A form appears for first name, last name, email and phone.
3. A price summary shows nights × rate plus a cleaning fee and a service fee, then a total.
4. Submit. A “Booking Confirmed” panel shows the dates, and the booked days become Unavailable on the calendar.

3.3 Contact the owner (guest)

1. Fill in Name, Email, Phone, Subject and Message in the “Send Us a Message” form.
2. Submit. The message should arrive in the admin Messages area (unread count shown on the Messages tab).

3.4 Manage the business (owner)

1. Open Admin from the top navigation and log in. A wrong login shows “Invalid credentials”.
2. Rooms: view all rooms (number, type, accessible, price, features), create a room, delete a room.
3. Report: view a month calendar; select dates to open a booking dialog (guest name, room, deposit paid, check-in and check-out).
4. Messages: a list of messages by name and subject, with an unread count on the tab and a delete control per row.
5. Branding: edit site name, contact details and location.
6. Return to the Front Page or Logout.

How the flows connect: a room created or edited in admin should appear on the public site; a public booking should appear in the admin Report; a public contact message should appear in admin Messages. These cross-links are where I expect the most interesting bugs.

3.5 Admin area in detail

| Admin page | What it contains | Observations and leads |
| --- | --- | --- |
| **Login** | Username and password fields and a Login button. A wrong login shows a red “Invalid credentials” banner. The top bar reads “Restful Booker Platform Demo” and shows Front Page and Logout links. | The message does not reveal which field was wrong, which is good practice. A Logout button is visible before logging in. The admin name differs from the public “Shady Meadows B&B”. |
| **Rooms** | Table of Room #, Type, Accessible (true/false), Price and Room details (features), with a ✖ delete control on each row. A create row below has room number, type (default Single), accessible (default false), price and checkboxes for WiFi, TV, Radio, Refreshments, Safe and Views.&#32; | There is no capacity field. The public home page showed 3 rooms. The public prices and features of the first three rooms match admin. The delete control has no label and does not ask for any confirmation, directly deletes the selected room. |
| **Report** | A calendar with Today, Back and Next controls to navigate to moths. Selecting dates opens a booking dialog with first name, last name, Room (select), Deposit paid? (default true), check-in and check-out, and Book and Cancel buttons. | The dialog opens for past dates, has no email or phone field (the public form asks for both) and defaults Deposit paid to true. |
| **Messages** | A list with Name and Subject columns and a ✖ delete control on each row. The tab shows an unread count.&#32; | The list shows unread messages, and for each message admin can see the senders details, including name, phone number, email ID and contents of message. New bookings and any complaints regarding rooms are mentioned in these messages. |
| **Branding** | Edit branding details of the front page | Expected to edit site name, contact details and location. |

## 4. Early observations that shaped my risk ranking

These are leads, not yet confirmed bugs, listed from highest to lowest risk. The first five are my top 5 risks.

| # | Observation | Why it matters |
| --- | --- | --- |
| 1 | A booking for the dates that were marked as unavailable was confirmed without any error. | **Double booking.** Two guests get the same room and dates. The guest arrives to no room, which means direct revenue loss and reputational damage. This is the heart of the product. |
| 2 | A booking for **1–4 Dec 2026** was confirmed while today is **5 Dec 2026**. Past days were not greyed out in the calendar. | Business rule gap: Bookings in the past |
| 3 | A **11-digit phone number** was accepted. And also alphabets were accepted in the phone number field. | Invalid contact data is stored, so the owner may not be able to reach the guest. |
| 4 | The admin booking dialog opens for past dates, has no email or phone field, and defaults Deposit paid to true. | Owner-created bookings may skip the checks guests face, and a deposit may be recorded as paid by default. |
| 5 | Confirmation page has **no booking reference, price or guest name**. | Guest has nothing to refer back to |
| 6 | Admin **Rooms** lists **two rooms numbered 101** (a Single and a Double). | Duplicate room number: data integrity |
| 7 | Admin shows accessibility as raw **true / false**; delete is a bare ✖ icon. The delete control has no label and does not ask for any confirmation, directly deletes the selected room. | Usability and risk of accidental deletion |
| 8 | Public room page shows “**Max 2 Guests**”, but the admin room form has **no capacity field**. | The owner cannot manage something guests rely on |
| 9 | Selected Dec 1–3, confirmation shows **2026-12-01 – 2026-12-04**, and its date format (ISO) differs from the home widget (dd/mm/yyyy). | Ambiguous check-out semantics, inconsistent formats |


## 5. Assumptions

- One property, one owner, one admin account.
- There is no online payment; confirmation is instant and any “deposit” is just a flag.
- Cleaning fee (£25) and service fee (£15) are fixed per booking, not per night.
- Check-out day is not charged and frees the room that day (3 nights shown for 1–4 Dec).
- Room numbers should be unique.
- Prices shown publicly should equal the prices stored in admin.
- The environment is shared and resets regularly, so existing data may come from other testers.
- Supported browsers: current Chrome, Firefox and Edge on desktop and mobile.
- The admin Report calendar should show every booking, including those made on the public site, and the owner can create bookings from it.
- Bold rows in Messages mean unread, and the number on the Messages tab counts unread messages.

## 6. Questions for the product owner

Booking rules

- Should bookings in the past be blocked? Is there a minimum notice period or a maximum stay length?
- Is the check-out date the day the guest leaves (not charged)? Should the screen say so?
- Which phone and email formats are valid, and are the validation limits intentional?
- Can a guest cancel or change a booking? Should they get a reference number or email confirmation?

Pricing

- Where is the source of truth for the total (screen, API or database)?
- Should the cleaning and service fees be shown before dates are chosen?

Admin and data

- Must room numbers be unique? What should happen to future bookings when a room is deleted?
- Is capacity (“Max 2 Guests”) meant to be editable in admin?
- Should the Report show every booking, including public ones? Should owner-created bookings block past dates and require an email and phone?
- Should Deposit paid default to true when the owner creates a booking?
- What do bold rows and the unread count in Messages mean, and should the list show a date and contact details?
- What are the admin password policy, session timeout and lockout rules?

Quality and compliance

- How long are contact messages and guest data retained?

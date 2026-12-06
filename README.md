# AlgoHire – QA Engineering Assessment

## 1. Project Overview

This repository contains my QA Engineering assessment, covering exploratory testing, test case design, UI and API validation, SQL data verification, bug reporting, and test strategy improvements.

The assessment focuses on identifying functional defects, validation gaps, API inconsistencies, and data integrity issues.

## 2. Scope of Testing

- Exploratory testing of the public booking application and admin panel.
- UI, functional, usability, and negative test case design.
- API testing using Postman.
- Chained API workflow testing, including authentication and booking CRUD operations.
- SQL data verification and integrity audits using PostgreSQL.
- Bug identification, reproduction, documentation, severity, and priority classification.
- Test strategy, regression planning, and improvement recommendations.

## 3. Test Environment

| Component | Environment |
|---|---|
| Operating System | Windows 11 |
| Browser | Google Chrome 159.0.8154.59 |
| API Testing Tool | Postman |
| Database | PostgreSQL |
| Public Application | https://automationintesting.online |
| Additional API Under Test | https://restful-booker.herokuapp.com |

## 4. Repository Structure

| Folder / File | Description |
|---|---|
| `api/` | Postman collection, environment, and authentication documentation |
| `bug-reports/` | Documented bugs with reproduction steps and expected versus actual results |
| `evidence/` | Screenshots and PDF evidence supporting testing findings |
| `exploratory-Testing/` | Exploratory testing sessions, charters, observations, and findings |
| `report/` | Product understanding and assessment documentation |
| `sql/` | SQL queries for database verification and data audits |
| `test-cases/` | Detailed test cases in Excel format |
| `test-strategy-improvements/` | Test strategy and improvement recommendations |

## 5. Key Testing Activities

- Explored public booking workflows and admin functionalities.
- Tested booking dates, availability, room management, and input validation.
- Verified API authentication, booking operations, room operations, and message handling.
- Identified API validation gaps, including invalid booking dates, negative prices, and bookings referencing non-existent rooms.
- Executed SQL audits to identify data integrity issues such as duplicate records, invalid booking dates, orphaned references, and payment inconsistencies.

## 6. Walkthrough Video

**Video Link:** https://drive.google.com/file/d/1VFI_gGfg5KwE-KG4Eh9oMkS0DVKZwogm/view?usp=sharing

The video demonstrates the chained API workflow and reproduction of an API validation defect.

## 7. AI Tools Used

AI tools were used to assist with organising documentation, refining test scenarios, reviewing SQL queries, and improving bug report clarity.
All suggestions were reviewed against actual test observations, API responses, and SQL outputs.
Test results and evidence were independently checked before being included in this repository.

## 8. Important Notes

- SQL audits were performed using the sample database provided in the assessment.
- Findings from the sample database are distinguished from observations made against the live test applications.
- API responses and screenshots are included as supporting evidence.
- Credentials and authentication tokens should not be shared in this repository.
# 📚 Library Management System (LMS) – Database Testing Project

## 📌 Project Overview

This project focuses on database design, implementation, and testing for a **Library Management System (LMS)** using MySQL.

The system is designed to manage books, library members, borrowing transactions, and book returns. The project focuses on validating database functionality, business rules, data handling, and borrowing workflows.

The project was managed using **Jira** following the Agile Scrum methodology, with tasks distributed among a team of six QA engineers.

## 🎯 Project Objectives

- Design and implement a relational database using MySQL.
- Validate book and member management operations.
- Test borrowing and returning transactions.
- Verify database constraints and business rules.
- Validate automatic database operations using SQL triggers.
- Test borrowing history and overdue book reporting.
- Manage test activities and defects using Jira.

## 🛠️ Technologies & Tools

| Tool | Purpose |
|---|---|
| MySQL | Database creation and testing |
| MySQL Workbench | Database management and SQL execution |
| Jira | Agile project management and task tracking |
| Excel / Google Sheets | Test case documentation |
| GitHub | Project documentation and version control |

## 🗄️ Database Structure

The project uses a MySQL database named `LibraryDB`, consisting of three main tables:

### 1. Books
Stores information about library books.

- `book_id` – Primary Key
- `title` – Book title
- `author` – Author name
- `category` – Book category
- `isbn` – Unique ISBN
- `publish_year` – Publication year
- `quantity` – Available copies

### 2. Members
Stores registered library members.

- `member_id` – Primary Key
- `full_name` – Member name
- `email` – Unique email address
- `phone` – Contact number
- `membership_date` – Registration date

### 3. Borrowing
Stores book borrowing and returning transactions.

- `borrowing_id` – Primary Key
- `member_id` – Foreign Key
- `book_id` – Foreign Key
- `borrow_date` – Borrowing date
- `due_date` – Expected return date
- `return_date` – Actual return date
- `status` – Borrowing status

## ⚙️ Database Features

The MySQL implementation includes:

**Constraints**
- Primary keys and foreign keys.
- Unique ISBN for books.
- Unique email for members.
- Check constraint to prevent negative book quantities.
- Check constraint to prevent return dates earlier than borrowing dates.

**Triggers**

- `trg_borrowing_before_insert`: Validates book availability and the maximum borrowing limit of five active books per member. Automatically calculates the due date (14 days).
- `trg_borrowing_after_insert`: Decreases available book quantity after borrowing.
- `trg_borrowing_before_update`: Updates the borrowing status to Returned or Late Return and prevents returning the same book twice.
- `trg_borrowing_after_update`: Increases available book quantity after a book is returned.

**Views**

- `vw_currently_borrowed`: Displays currently borrowed books and member information.
- `vw_overdue_books`: Displays overdue books and the number of overdue days.
- `vw_borrow_history`: Displays complete borrowing history.

**Indexes**

Indexes are created on member ID, book ID, and due date/return date to support borrowing-related searches.

## 🧪 Testing Scope

Testing is based on the Business Requirements Document (BRD), Agile User Stories, and the project Test Plan.

The main testing modules include:

| Module | Testing Activities |
|---|---|
| Book Management | Adding books, mandatory fields, unique ISBN, quantity validation, editing book information |
| Member Management | Member registration, mandatory fields, unique email |
| Borrowing | Book availability, maximum five active borrowings, due date calculation, quantity reduction |
| Returning | Return date validation, status updates, quantity restoration |
| Reporting | Borrowing history, currently borrowed books, overdue books |

### Testing Techniques

- Functional Testing
- Positive Testing
- Negative Testing
- Boundary Value Analysis
- Equivalence Partitioning
- Decision Table Testing
- Error Guessing
- Integration Testing
- End-to-End Testing
- Database Validation using MySQL queries

**Note:** Security, performance, and data integrity testing are identified as out of scope in the approved Test Plan.

## 📋 Jira Project Management

The project was organized using Agile Scrum methodology.

The work was divided into four main Epics:

1. Book Management
2. Member Management
3. Borrowing & Returning
4. Reporting

User Stories and individual QA tasks were linked to their corresponding Epics.

The Jira workflow included:

`To Do → In Progress → In Review → Done`

Defects were documented and tracked through Jira using the following lifecycle:

`New → Assigned → In Progress → Fixed → Retest → Closed`

The project was planned as a 72-hour sprint across three days.

## 🚀 How to Run the Database

1. Install MySQL Server and MySQL Workbench.
2. Open MySQL Workbench and connect to your database server.
3. Open the SQL script included in this repository.
4. Execute the script to create the `LibraryDB` database and its tables, constraints, triggers, indexes, views, and sample data.
5. Run the validation queries to verify the database operations.

Example queries:

```sql
USE LibraryDB;

-- View all books
SELECT * FROM Books;

-- View all members
SELECT * FROM Members;

-- View borrowing history
SELECT * FROM vw_borrow_history;

-- View currently borrowed books
SELECT * FROM vw_currently_borrowed;

-- View overdue books
SELECT * FROM vw_overdue_books;

-- Check available book quantities
SELECT book_id, title, quantity
FROM Books;
```

## 👥 Team Members

This project was completed by a team of six QA engineers:

| Team Member | Responsibility |
|---|---|
| Ahmed Bilal | Book Management |
| Kareem Gomaa | Member Management |
| Mohamed Abdelhady | Borrowing |
| Mohamed Hassen | Returning |
| Mohamed Adel | Borrowing History & Overdue Reports |
| Ziad Elsayed | Test Lead / Scrum Master |

## 📦 Project Deliverables

- Business Requirements Document (BRD)
- Agile User Stories
- Test Plan
- MySQL Database Script
- Test Scenarios and Test Cases
- Requirements Traceability Matrix (RTM)
- Jira Tasks and Defect Reports
- Test Execution Results
- Test Summary Report

## 🎓 Project Outcome

This project demonstrates practical experience in database testing, SQL implementation, validating business rules, relational database concepts, and Agile project management.

It also provides hands-on experience with MySQL triggers, views, constraints, indexes, and database validation through different positive and negative test scenarios.

---

**Project:** Library Management System (LMS)  
**Database:** LibraryDB  
**Database Technology:** MySQL  
**Methodology:** Agile Scrum  
**Project Management:** Jira  
**Team Size:** 6 QA Engineers

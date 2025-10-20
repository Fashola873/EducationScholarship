# Education Scholarship Program Smart Contract

**Description:**
A secure and transparent **educational scholarship distribution system** built on the **Stacks blockchain**, designed to ensure fairness, accountability, and performance-based fund allocation.
This smart contract enables institutions to manage scholarship programs, track disbursements, verify academic performance, and ensure only eligible students receive funding.

---

## Overview

This contract provides a decentralized framework for **creating, funding, and managing scholarship programs**.
It supports:

* **Institution registration and verification**
* **Scholarship program creation and funding**
* **Recipient registration, GPA validation, and award tracking**
* **Secure, auditable disbursement records**
* **Administrative oversight for verification and accreditation**

---

## Key Features

1. **Institution Management:**

   * Register universities, foundations, and auditors.
   * Verify and accredit institutions by the admin.

2. **Scholarship Program Lifecycle:**

   * Create and fund scholarship programs with budget controls.
   * Allocate scholarships to eligible recipients based on GPA performance.
   * Complete programs once disbursement is finished.

3. **Recipient Management:**

   * Register scholarship recipients with GPA and institution data.
   * Ensure GPA meets the minimum performance requirement (3.0 GPA).
   * Track total funds awarded per student.

4. **Disbursement Tracking:**

   * Record every payment with GPA verification.
   * Maintain total awarded statistics for full transparency.

5. **Administrative Controls:**

   * Verify and accredit institutions.
   * Transfer administrative ownership securely.

---

## Constants

| Constant                 | Description                                                 |
| ------------------------ | ----------------------------------------------------------- |
| `MAX_SCHOLARSHIP_AMOUNT` | Maximum scholarship amount (500 million STX).               |
| `MIN_GPA_REQUIREMENT`    | Minimum GPA requirement (3.0, represented as 300).          |
| `PROGRAM_STATUS`         | Represents program lifecycle: active, suspended, completed. |
| `INSTITUTION_TYPES`      | Defines categories: university, foundation, auditor.        |

---

## Error Codes

| Code                                  | Meaning                                             |
| ------------------------------------- | --------------------------------------------------- |
| `ERR_UNAUTHORIZED`                    | Unauthorized action attempted.                      |
| `ERR_NOT_FOUND`                       | Record not found.                                   |
| `ERR_INVALID_STATE`                   | Operation not valid in current state.               |
| `ERR_INSUFFICIENT_FUNDS`              | Insufficient program or platform funds.             |
| `ERR_INVALID_INPUT`                   | Invalid input or data format.                       |
| `ERR_DUPLICATE_ENTRY`                 | Duplicate institution, program, or recipient entry. |
| `ERR_AMOUNT_EXCEEDS_LIMIT`            | Amount exceeds defined limit or budget.             |
| `ERR_PERFORMANCE_REQUIREMENT_NOT_MET` | GPA or performance requirement not satisfied.       |

---

## Data Structures

* **Institutions** — stores registered institutions and their verification/accreditation state.
* **Scholarship Programs** — defines each program’s metadata, administrator, budget, and award details.
* **Recipients** — stores recipient information, GPA, and awarded amounts.
* **Disbursement Records** — logs all scholarship payouts and GPA verifications.

---

## Core Functions

### 1. Institution Management

* `register-institution(institution-type, name)` – Register a new institution.
* `verify-institution(institution)` – Admin verifies the institution.
* `accredit-institution(institution)` – Admin accredits a verified institution.

### 2. Scholarship Program Management

* `create-scholarship-program(name, budget, field-of-study)` – Create a new scholarship program.
* `fund-scholarship-program(program-id, amount)` – Fund the program’s budget.
* `complete-scholarship-program(program-id)` – Mark program as completed.

### 3. Recipient Management

* `register-scholarship-recipient(program-id, recipient-id, name, scholarship-amount, gpa)` – Register a recipient.
* `disburse-scholarship(program-id, recipient-id, amount, gpa-verified)` – Disburse funds to a recipient.

### 4. Administrative Controls

* `transfer-program-admin(new-admin)` – Transfer contract administrative rights.

---

## Security and Validation

* All operations are **guarded with assertions** to prevent unauthorized access or invalid states.
* Funds are transferred securely using `stx-transfer?`.
* GPA and input validations ensure data consistency.
* Admin-only functions maintain overall system integrity.

---

## Contract Flow Summary

1. **Institution Registration → Verification → Accreditation**
2. **Institution Creates Scholarship Program → Funds It → Registers Recipients**
3. **Disbursement Occurs Based on GPA Verification**
4. **Program Completion Once Fully Awarded**

---

## Example Use Case

* **A verified university** creates a scholarship program in Engineering with a 100 million STX budget.
* It registers ten recipients, each with GPA ≥ 3.0.
* Disbursements are logged as students maintain GPA.
* Once all awards are disbursed, the program is marked as **completed**.

---

## Summary

This smart contract establishes a **trustless scholarship framework**, promoting accountability and transparency in education funding.
By combining **on-chain verification**, **GPA-based performance checks**, and **auditable fund allocation**, it ensures fair access to scholarships for deserving students while maintaining oversight by verified institutions and administrators.

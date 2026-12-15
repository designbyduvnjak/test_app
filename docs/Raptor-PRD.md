# Raptor — Product Requirements Document (MVP)

| | |
|---|---|
| **Product** | Raptor — household expense tracker (iOS and Android) |
| **Document owner** | Zejneba Duvnjak-Beso (Product Design) |
| **Status** | Living document, v1.3 |
| **Last updated** | 15 December 2026 |
| **Based on** | MVP Scope v0.1 (25 Nov 2026), Figma file “RAPTOR 🔥” (App screens, Foundations, Components) |
| **Build** | Flutter, single codebase for iOS and Android |

> **For Claude Code:** this is the starting product document, not a fixed specification. It changes as we make decisions while building.
> - **Decisions made in our conversations win over this file.** When a decision changes or adds behaviour, update the matching section here and add a line to the Decision log (§14) in the same change.
> - **Design lives in the code.** Colours, type, spacing and components are implemented in the app’s theme and shared widgets; use them and don’t redefine values. Figma is the visual reference for screens.
> - If this file, the code and Figma disagree, ask before choosing.
> - Items marked **[Open]** are not decided yet: don’t invent an answer, build the simplest version and leave a `TODO(product):` comment.

---

## 1. Overview

### 1.1 Problem
Households spend money in many small purchases (bakery, coffee, groceries) and a few large bills (electricity, heating, utilities). Most people don’t know how the month is going until it is over. Existing tools are either bank-connected finance apps that feel complicated and expose data to a bank, or spreadsheets that take manual work and get abandoned.

### 1.2 Solution
Raptor is a calm, simple app for a household of up to two people to log what they spend, keep track of bills, and always know how much is left for the month. Adding an expense takes a few seconds, either by typing the amount or by scanning a receipt, and the app shows where the money goes.

### 1.3 Product principles
1. **What’s left comes first.** Every main screen leads with what is left to spend or pay.
2. **Fast to add.** Amount first, everything else has a sensible default.
3. **Private.** Data stays in the household’s own space; no bank connection in the MVP.
4. **Calm, plain language.** Short sentences, money talked about plainly, never shaming.
5. **Undo over confirm.** Reversible actions use a toast with Undo; dialogs only when changes would be lost.

---

## 2. Goals and non-goals

### 2.1 Goals (MVP)
- A user can log an expense in under 10 seconds.
- A household of two shares one monthly plan, one expense list and one bill list.
- The user always sees: spent so far, left to spend, daily amount to stay on plan.
- Bills are tracked with due dates and must be marked paid by the user.
- Basic insights: spending by day, by category, cash vs card.

### 2.2 Non-goals (MVP)
- Bank or card account connections (Apple Pay connection is V2, if at all).
- Households larger than 2 members.
- Dark mode (light mode only).
- Storing receipt photos (only the extracted items are kept).
- Budgets per category, savings goals, investments, income tracking.
- Web app.

---

## 3. Target users

| Persona | Description | Main need |
|---|---|---|
| **Household manager** | Adult who handles most day-to-day shopping and bills for a couple or family. Not finance-savvy. | Know if the month is on track without doing maths. |
| **Partner** | Second household member who also spends from the same budget. | Add their own purchases quickly; see what is left. |

Primary market: Bosnia and Herzegovina (currency KM / BAM), app language English and Bosnian.

---

## 4. Success metrics

| Metric | Target (first 3 months after launch) |
|---|---|
| Onboarding completion | ≥ 70% of installs |
| Activation: first expense added within 24 h of sign-up | ≥ 60% |
| Weekly active users who add ≥ 3 expenses / week | ≥ 40% of WAU |
| Median time to add an expense (manual) | < 10 s |
| Households with 2 members | ≥ 30% of active households |
| Day-30 retention | ≥ 25% |
| Free → paid conversion | **[Open]** depends on paywall model |

---

## 5. Release scope

| Release | Contents |
|---|---|
| **MVP** | Onboarding, sign-up / login, paywall, Home, Add expense (manual and **scan receipt**), Expenses list with search and filters, Expense details, Edit expense, Bills, Insights, Household (2 members), Notifications, Settings |
| **V2** | Speak to add, Apple Pay connection (to be validated) |

---

## 6. Functional requirements

Priority: **P0** = must have for MVP, **P1** = should have, **P2** = nice to have.

### 6.1 Onboarding
| ID | Requirement | Priority |
|---|---|---|
| ONB-1 | User sets a **monthly plan** (amount in KM). A value is pre-selected and can be changed. | P0 |
| ONB-2 | User chooses whether **bills are included or excluded** from the monthly plan (see §7.2). | P0 |
| ONB-3 | User can add bills: name, amount, due date (optional), recurring yes/no. Can be skipped. | P0 |
| ONB-4 | User can invite one household member (max 2 people per household). Can be skipped. | P0 |
| ONB-5 | Onboarding can be finished in under 2 minutes; every step except the plan is skippable. | P1 |
| ONB-6 | **[Open]** Anonymous start vs sign-up during onboarding (research pending). Default for the build: sign-up after onboarding, before the first save to the cloud. | — |

### 6.2 Authentication
| ID | Requirement | Priority |
|---|---|---|
| AUTH-1 | Sign up and log in with Apple, Google and email. | P0 |
| AUTH-2 | Invited member joins the inviter’s household via an invite link. | P0 |
| AUTH-3 | Log out and delete account (required by App Store / Play). | P0 |

### 6.3 Paywall
| ID | Requirement | Priority |
|---|---|---|
| PAY-1 | Subscription paywall shown at a defined point (**[Open]**: after onboarding or after a trial). | P0 |
| PAY-2 | Monthly and yearly plans via App Store / Google Play in-app purchase. Restore purchases. | P0 |
| PAY-3 | One subscription covers the whole household. **[Open]** confirm. | P1 |

### 6.4 Home
| ID | Requirement | Priority |
|---|---|---|
| HOME-1 | Top bar: profile initial (opens Settings) and notifications button. Header: “Your household” + today’s date (e.g. “Sunday, 29 November”). | P0 |
| HOME-2 | **Spending card**: month name, gauge of spent vs plan, “Spent so far”, “Left”, “Plan”. | P0 |
| HOME-3 | Two tiles under the gauge: **Left to spend** (+ “N days to go”) and **Daily** (+ “to stay on plan”). Calculations in §7.1. | P0 |
| HOME-4 | **Recent purchases**: latest expenses with category tile, store name, “Person · Method”, amount and day/time. Tap opens Expense details. | P0 |
| HOME-5 | Reminder card on Home when a bill is overdue and unpaid. | P1 |
| HOME-6 | Floating bottom navigation: Home, Expenses, + (Add), Bills, Insights. | P0 |
| HOME-7 | Tapping **+** opens the Add menu above the nav (+ turns into ×) with **Scan receipt** and **Add manually**. | P0 |
| HOME-8 | **Bills**: unpaid bills first (overdue on top, then by due date), then the most recently paid bill this month. Each shows a due-date tile, name, status (“Overdue · 19 days”, “Due tomorrow”, “Paid on 1 Nov”) and amount. Hidden when there are no bills. | P0 |
| HOME-9 | **Where your money went**: this month’s spending by category as a donut with the total in the middle; the four largest categories, then the rest grouped; shares add up to 100%. Hidden when nothing is spent this month. | P0 |

### 6.5 Add expense
| ID | Requirement | Priority |
|---|---|---|
| ADD-1 | **Step 1 – Enter amount**: large amount display with a custom number keypad, decimal point and backspace. Quick amounts: 5, 10, 20, 50 KM. | P0 |
| ADD-2 | Step 1 toggles: **Paid with** (Cash / Card) and **Paid by** (household members). Defaults: last used method, current user. | P0 |
| ADD-3 | Date defaults to today; a “Today” button in the top bar opens a date picker (past dates only). | P0 |
| ADD-4 | “Continue” is disabled while the amount is 0. | P0 |
| ADD-5 | **Step 2 – Enter details**: store name (required), description (optional), category (required, chips with icons; the first one starts selected). Bills is offered only when bills are included in spending (§7.2), so 11 or 10 categories. | P0 |
| ADD-6 | **Step 3 – Saved**: the expense shows as a receipt over Home. After a moment (or on tap) it tears along its perforation: the top half flies into Spent so far, which counts up to the new total, and the rest falls away. The expense then shows on Home and in Expenses. With a screen reader on, the receipt stays until tapped; with reduced motion, it fades instead. | P0 |
| ADD-7 | Store name suggestions from previous expenses; picking one pre-selects its last category. | P1 |
| ADD-8 | Amount over the remaining plan shows a warning but never blocks saving. | P1 |

### 6.6 Scan receipt
| ID | Requirement | Priority |
|---|---|---|
| SCAN-1 | User takes a photo of a receipt (or picks one from the gallery **[Open]**); the app reads store, date, total and line items. | P0 |
| SCAN-2 | The photo is **not stored**. Only the extracted data is saved. | P0 |
| SCAN-3 | Items are always in **pieces** (no kg / litre units). Quantity × unit price = item total. | P0 |
| SCAN-4 | User reviews and edits the result in Edit expense before saving; category is suggested from the store. | P0 |
| SCAN-5 | If reading fails or the receipt is unclear, the user can retry or continue with Add manually, keeping whatever was read. | P0 |
| SCAN-6 | **[Open]** Receipt-reading technology: on-device OCR (e.g. ML Kit) or a cloud service, and its cost per scan. | — |

### 6.7 Expenses (list, search, filters)
| ID | Requirement | Priority |
|---|---|---|
| EXP-1 | List of all expenses grouped by day (“Today”, “27 November 2026”). Rows hide the time. | P0 |
| EXP-2 | Category chips row: All (default, always one active) + each category. | P0 |
| EXP-3 | Search by store, item or category. States: recent searches, results, no results. Query stays after the keyboard closes. | P0 |
| EXP-4 | Filters sheet (category, person, payment method, date range). Filter button shows the count of active filters. States: changed, no matches, applied, applied with no results. | P1 |
| EXP-5 | Swipe / long-press actions on a row: edit, delete (with Undo). | P2 |

### 6.8 Expense details
| ID | Requirement | Priority |
|---|---|---|
| DET-1 | Bottom sheet with store, amount, date, tags (category, person, method), description if any, and items if any. | P0 |
| DET-2 | Up to 10 items shown; more than 10 collapsed with “Show all”. | P0 |
| DET-3 | ⋯ menu: Edit expense, Delete expense (destructive, last). Delete asks for confirmation. | P0 |

### 6.9 Edit expense
| ID | Requirement | Priority |
|---|---|---|
| EDIT-1 | Form sections: Details (name, description, category) and Payment (amount, paid with, paid by). | P0 |
| EDIT-2 | Items list: add, edit (name, quantity, unit price, item total), remove with Undo toast. | P0 |
| EDIT-3 | Editing the item total updates the unit price; editing quantity or unit price updates the total. | P0 |
| EDIT-4 | Amount follows the items total by default (“Calculated from N items”). If the user types the amount by hand, it stops following and shows “Use items total”. | P0 |
| EDIT-5 | If items don’t add up to the amount, show the Totals notice with “Change amount to X KM”. | P0 |
| EDIT-6 | Item with no price shows an error and blocks saving. | P0 |
| EDIT-7 | Closing with unsaved changes shows the **Discard changes?** dialog (Discard changes / Keep editing). Uses the Primary button, not Destructive. | P0 |

### 6.10 Bills
| ID | Requirement | Priority |
|---|---|---|
| BILL-1 | Summary card: “Left to pay in [Month]”, amount, “X KM paid of Y KM”, progress bar, “N of M paid”. | P0 |
| BILL-2 | Sections: **Overdue** (always first, with explanation) and **Coming up**. Each row: icon (reminder or recurring), name, amount, due text, “Mark paid”. | P0 |
| BILL-3 | Bill fields: name, amount, due date (optional), recurring (monthly) yes/no. Add, edit, delete. | P0 |
| BILL-4 | The user must mark a bill as paid; nothing is paid automatically. | P0 |
| BILL-5 | Unpaid bill at month end moves to the next month (stays overdue). | P0 |
| BILL-6 | Recurring bills are created again for each new month. | P0 |
| BILL-7 | Paid bills stay visible in their month as paid. | P1 |

### 6.11 Insights
| ID | Requirement | Priority |
|---|---|---|
| INS-1 | Summary: “Everyday spending · [Month]”, amount, change vs the same point last month (bills excluded). | P0 |
| INS-2 | **Spending by day** bar chart, period switch “Last 7 days” / “[Month]”, today highlighted, dashed average line. | P0 |
| INS-3 | Stat tiles: Average per day, Busiest day. | P0 |
| INS-4 | **Where the money goes**: donut chart by category. | P1 |
| INS-5 | Cash vs card split. | P1 |
| INS-6 | Most bought items / stores (grouping by how many times bought). | P2 |

### 6.12 Household
| ID | Requirement | Priority |
|---|---|---|
| HH-1 | Max 2 members. Owner can invite, the invitee accepts via link. Pending invite visible. | P0 |
| HH-2 | Both members see and edit the same expenses, bills and plan. Every expense records who paid. | P0 |
| HH-3 | Changes by one member appear for the other without manual refresh (near real time). | P0 |
| HH-4 | Owner can remove the other member; a member can leave. | P1 |

### 6.13 Notifications
| ID | Requirement | Priority |
|---|---|---|
| NOT-1 | Bill reminders: before the due date (default 3 days, **[Open]**) and on overdue. | P0 |
| NOT-2 | In-app notifications list behind the bell icon. | P1 |
| NOT-3 | Partner activity (e.g. “Amer added 48.90 KM at Konzum”) — **[Open]** research. | P2 |
| NOT-4 | Each notification type can be turned off in Settings. | P0 |

### 6.14 Settings
| ID | Requirement | Priority |
|---|---|---|
| SET-1 | Monthly plan (goal). | P0 |
| SET-2 | Bills included / excluded. | P0 |
| SET-3 | Household members. | P0 |
| SET-4 | Language: English, Bosnian. | P0 |
| SET-5 | Currency (default KM). **[Open]** which other currencies. | P1 |
| SET-6 | Notifications. | P0 |
| SET-7 | Subscription (manage, restore). | P0 |
| SET-8 | Account: log out, delete account. | P0 |

---

## 7. Business rules and calculations

### 7.1 Monthly numbers (Home)
- **Month** = calendar month in the device time zone.
- **Spent so far** = sum of expenses in the current month (+ paid bills if bills are included).
- **Left** = Plan − Spent so far (never shown below 0 on the tiles; the gauge turns red when over plan).
- **Days to go** = days remaining in the month, including today.
- **Daily** = Left ÷ Days to go.
- All amounts shown with two decimals and “KM” after the number: `826.12 KM`. Expenses are shown without a minus sign.

### 7.2 Bills included vs excluded
- **Included**: paid bills count towards Spent so far and reduce Left.
- **Excluded**: bills don’t change the Home numbers; they are tracked only on the Bills screen, and Bills can’t be picked as an expense category.
- Insights “Everyday spending” always excludes bills.

### 7.3 Money handling
- Store money as integers in the smallest unit (fening, × 100). Never use floating point for money.
- UI uses a dot as the decimal separator; input accepts dot and comma.

### 7.4 Categories (fixed list for MVP)
Groceries, Coffee out, Eating out, Bills, Home, Transport, Health, Clothes, Kids, Fun, Other. Each has a fixed colour and glyph (see design system).

### 7.5 Items
- Quantity is always in pieces.
- Item total = quantity × unit price, rounded to 2 decimals.

---

## 8. Data model (proposed)

| Entity | Key fields |
|---|---|
| `Household` | id, name, planAmount, billsIncluded, currency, createdAt |
| `Member` | id, householdId, userId, name, initial, colour, role (owner/member), status (active/pending) |
| `Expense` | id, householdId, paidByMemberId, storeName, description?, categoryId, amount, paymentMethod (cash/card), date, amountFollowsItems, createdAt, updatedAt |
| `ExpenseItem` | id, expenseId, name, quantity, unitPrice, total |
| `Bill` | id, householdId, name, amount, dueDate?, isRecurring, month, status (upcoming/overdue/paid), paidAt?, paidByMemberId? |
| `Notification` | id, householdId, type, payload, readAt? |
| `Settings` | userId, language, notification preferences |

---

## 9. Non-functional requirements

| Area | Requirement |
|---|---|
| **Platforms** | iOS 16+ and Android 9+ (**[Open]** confirm minimum versions). Phones only, portrait. |
| **Tech** | Flutter (stable), feature-first folder structure, design tokens in the theme, no hard-coded colours or sizes in screens. |
| **Backend** | **[Open]** Needs auth, a shared database with real-time sync for 2 members, and push notifications (e.g. Firebase or Supabase). |
| **Offline** | Adding an expense works offline and syncs when back online. |
| **Performance** | Cold start < 2 s on a mid-range phone; Home renders from local data first. |
| **Privacy** | No bank access, no receipt photos stored, no selling of data. GDPR-compliant account deletion. |
| **Accessibility** | Touch targets ≥ 44 pt (iOS) / 48 dp (Android); text contrast ≥ 4.5:1; supports system text size; every icon button has a label. |
| **Localization** | English and Bosnian; all strings in localization files from day one. |
| **Theme** | Light mode only. |
| **Quality** | `flutter analyze` with no warnings; unit tests for all calculations in §7; widget tests for key flows. |

---

## 10. Design references

- **Figma:** [“RAPTOR 🔥”](https://www.figma.com/design/lSfgOKMDfLw3gj8p5CNlAB/RAPTOR-%F0%9F%94%A5?node-id=118-67&t=9eUrQSsggeOrcZVc-1) — pages *App screens* (all flows, named `Flow / Screen / State`), *Foundations*, *Components*.
- **Design system:** implemented in the code (theme tokens and shared widgets). The code is where design values live; `Raptor-Design-System.html` was the starting reference.
- Font: Figtree (Regular, Medium, SemiBold). Primary colour Black `#0B0B0C`, accent Sky `#BFD9FF`.
- New screens reuse the existing shared widgets; a new component is added to the shared widgets first, then used.

---

## 11. Analytics events (proposed)

`onboarding_started`, `onboarding_completed`, `plan_set`, `member_invited`, `member_joined`, `expense_add_started`, `receipt_scan_started`, `receipt_scan_failed`, `expense_added` (method, category, source: manual/scan), `expense_edited`, `expense_deleted`, `bill_added`, `bill_marked_paid`, `search_used`, `filter_applied`, `insights_viewed`, `paywall_viewed`, `subscription_started`.

No amounts, store names or item names are sent to analytics.

---

## 12. Open questions

| # | Question | Owner |
|---|---|---|
| 1 | Which currencies besides KM do we support? | Product |
| 2 | Anonymous start or sign-up during onboarding? How long should onboarding be? | Product / research |
| 3 | Paywall: when is it shown, trial length, prices, one subscription per household? | Product |
| 4 | Notification logic: reminder timing, partner activity, quiet hours. | Product / research |
| 5 | Backend choice (Firebase, Supabase, other). | Engineering |
| 6 | Minimum iOS and Android versions. | Engineering |
| 7 | Receipt reading: on-device or cloud, gallery upload or camera only? | Product / Engineering |
| 8 | Design open points from the Figma review (two reds, Chip selected style, hard-coded colours). | Design |

---

## 13. Milestones (proposed)

| Phase | Scope |
|---|---|
| 1. Foundation | Project setup, theme from design tokens, navigation shell, local database, money utilities with tests |
| 2. Core loop | Add expense (manual), Home with calculations, Expenses list, Expense details |
| 3. Edit & items | Edit expense, items, totals logic, discard dialog |
| 3b. Scan receipt | Camera, receipt reading, review in Edit expense (needs phase 3) |
| 4. Bills | Bills screen, add/edit, mark paid, month rollover |
| 5. Insights | Summary, bar chart, stat tiles |
| 6. Accounts & household | Auth, backend sync, invite flow |
| 7. Onboarding, settings, notifications, paywall | Remaining MVP screens |
| 8. Polish & release | Accessibility pass, localization, store assets, beta testing |

---

## 14. Decision log

Every product decision made while building goes here, newest first, and the affected section above is updated in the same change.

| Date | Decision | Sections changed |
|---|---|---|
| 15 Dec 2026 | Add expense step 3: the saved receipt tears and its top half flies into Spent so far on Home. | §6.5 |
| 15 Dec 2026 | Bills is an expense category only when bills are included in spending. | §6.5, §7.2 |
| 15 Dec 2026 | Home also shows Bills and Where your money went, as designed in Figma (Home / Default / Full page). | §6.4 |
| 14 Dec 2026 | Scan receipt moves from V1 into the MVP. | §5, §6.4, §6.6, §11, §12, §13 |
| 14 Dec 2026 | The design system lives in the code; the HTML file was only the starting point. | Header note, §9, §10 |
| 14 Dec 2026 | This PRD is a living starting document; decisions made while building win over it. | Header note |

## 15. Change history

| Date | Version | Change |
|---|---|---|
| 15 Dec 2026 | 1.3 | Add expense: Bills category depends on the bills setting (ADD-5); step 3 receipt animation (ADD-6). |
| 15 Dec 2026 | 1.2 | Home gets Bills and Where your money went (HOME-8, HOME-9), from Figma. |
| 14 Dec 2026 | 1.1 | Scan receipt in MVP, design lives in code, PRD becomes a living document with a decision log. |
| 14 Dec 2026 | 1.0 | First PRD, based on MVP Scope v0.1 and the Figma screens. |

# MTN-BROADBAND-DATABASE
# MTN Broadband Database Design

## About the project

This project is a relational database for a broadband business, modelled on MTN Broadband and built in **MySQL**. It brings together everything a broadband provider needs to track in one place: customers and their addresses, the plans they subscribe to, payments, data usage, network towers and outages, customer support, and field installations.

The finished database has **15 connected tables** and **16 foreign key relationships**. It is documented with an entity relationship diagram (ERD), a full schema document, and a management recommendation on the data system to use and how data science can be applied to the business.

## The problem

A broadband provider generates data from many directions at once: who the customers are, which plan each one pays for, how much data they use, which towers are failing, which complaints are open and which installations are scheduled. When this information is spread across separate files, it cannot be combined to answer business questions such as:

- Which customers are likely to cancel their subscription?
- Which towers cause the most outages?
- How long does it take to resolve a support ticket?
- Which plans bring in the most revenue?

The goal was to design one structured database where every fact is stored once, linked to the right record, and protected from bad data, so that analysis in SQL, Power BI and Python becomes straightforward.

## How the project was done

1. **Defined the scope.** The database covers MTN's broadband service only, not SIM or voice services.
2. **Identified what needs to be stored.** The business was broken into areas: customers, products and transactions, network, and support and field work. Each area became one or more tables.
3. **Designed each table.** For every table I chose the columns, data types, primary key, required fields (`NOT NULL`), fields that must not repeat (`UNIQUE`) and default values.
4. **Built the database in MySQL Workbench.** The tables were created in an order that lets each foreign key point to a table that already exists. Two relationships (`installation_records` to `service_technicians`, and `support_tickets` to `support_staff`) were added afterwards with `ALTER TABLE`, because their parent tables came later.
5. **Linked and verified the relationships.** I queried MySQL's own `information_schema` to confirm that all 16 foreign keys exist and point to the right columns.
6. **Generated the ERD.** Reverse engineering the finished database in Workbench produced the diagram, so it matches the real tables exactly.
7. **Documented the schema.** Every table, column, data type, key and constraint is written up in a schema document.
8. **Wrote the management recommendation.** It recommends MySQL as the data system and shows how data science can use the database.

## What was built

The 15 tables, grouped by business area:

| Area | Tables |
|---|---|
| Customers | `customers`, `customer_addresses`, `devices`, `customer_devices` |
| Products and transactions | `broadband_plans`, `subscriptions`, `payments`, `data_usage` |
| Network | `network_towers`, `coverage_areas`, `network_outages` |
| Support and field work | `support_tickets`, `support_staff`, `service_technicians`, `installation_records` |

How the tables connect:

- A **customer** has many addresses, subscriptions, assigned devices, support tickets and installations.
- A **subscription** belongs to one customer and one plan, and has many payments and usage records.
- A **tower** has many coverage areas, outages and assigned technicians.
- A **support ticket** belongs to a customer and can be assigned to a support staff member.
- An **installation record** ties together a customer, an address, a technician and a device.

### Design decisions

- Every table has an auto-numbered primary key.
- Required information uses `NOT NULL`, such as customer names, plan price, subscription dates and tower codes.
- Values that must not repeat use `UNIQUE`, such as customer email, device serial number, MAC address, payment transaction reference and tower code.
- Status columns have sensible defaults, such as `Active` for accounts and subscriptions, `Pending` for payments and installations, and `Open` for tickets.
- Some links are optional on purpose. A ticket can exist before a staff member is assigned, and an installation can be booked before a technician is chosen.

## Entity relationship diagram

![MTN Broadband ERD](erd/mtn_broadband_erd.png)

## Management recommendation

The recommendation document proposes **MySQL** as the data management system, because broadband data is highly connected, payments need to be recorded safely, and the data is queried with SQL and fed into Power BI and Python.

It then maps seven data science uses to the tables that support them:

| Use | Tables it draws on |
|---|---|
| Customer segmentation | `customers`, `subscriptions`, `data_usage`, `payments` |
| Churn prediction | `subscriptions`, `payments`, `data_usage`, `support_tickets` |
| Network failure prediction | `network_outages`, `network_towers`, `coverage_areas` |
| Revenue forecasting | `payments`, `subscriptions`, `broadband_plans` |
| Plan recommendation | `data_usage`, `subscriptions`, `broadband_plans` |
| Complaint trend analysis | `support_tickets`, `support_staff` |
| Installation delay prediction | `installation_records`, `service_technicians`, `customer_addresses` |

It closes with a four-phase implementation plan (foundation, reporting, modelling, monitoring) and the main risks: data quality, customer privacy, data loss and model drift.

## Tools used

MySQL 8, MySQL Workbench, SQL, Microsoft Word

## How to run it

1. Open `sql/mtn_broadband_schema.sql` in MySQL Workbench.
2. Run the whole script (**Query → Execute All**). It creates the `mtn_broadband` database, all 15 tables and every foreign key.
3. Run `SHOW TABLES;` to confirm 15 tables. The foreign key check at the end of the script returns 16 rows.

## Repository contents

```
├── README.md
├── sql/
│   └── mtn_broadband_schema.sql
├── erd/
│   └── mtn_broadband_erd.png
└── docs/
    ├── MTN_Broadband_Database_Schema.docx
    └── MTN_Broadband_Management_Recommendation.docx
```

## Author

**Prince (Agwu Izuchukwu Shedrack)**
Data Analyst based in Lagos, Nigeria, working with SQL, Excel, Power BI and Python.

- GitHub: [PrinceThe-Analyst](https://github.com/PrinceThe-Analyst)
- LinkedIn: [linkedin.com/in/agwu-izuchukwu-2a5a0635b](https://www.linkedin.com/in/agwu-izuchukwu-2a5a0635b)

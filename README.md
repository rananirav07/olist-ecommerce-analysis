# Olist | E-commerce performance in Brazil

I built this report to look at sales and delivery together. A state can generate a large share of sales while customers there still experience long delivery times. I wanted to see where those patterns overlap and how customers rate orders that arrive late.

[Power BI report](olist.pbix) · [DAX formulas](docs/model.md) · [PostgreSQL checks](sql/checks.sql) · [Database setup](docs/setup.md)

![Executive overview](screenshots/01-overview.png)

[View all five pages as a PDF](olist.pdf)


## How I read the report

| Page | What I look for |
| --- | --- |
| Executive overview | Which customer states and categories account for the most GMV? |
| Sales and products | Did sales rise because more orders came in, or did shoppers spend more per order? |
| Customers and payments | How many customers placed a second order in the selected period? How does order value vary by payment method? |
| Delivery and reviews | How does the share of low ratings change between on-time and late deliveries? |
| Sellers and regions | Where are customers spending, and where are the sellers fulfilling those orders based? |

![Sales and products](screenshots/02-sales.png)
![Customers and payments](screenshots/03-customers.png)
![Delivery and reviews](screenshots/04-delivery.png)
![Sellers and regions](screenshots/05-sellers.png)


## Data Model

![Data Model](screenshots/data-model.png)

The report uses a sales fact table connected to a dedicated date dimension through the purchase date. A one-to-many relationship enables time-based filtering and analysis across all five dashboard pages.

## A closer look at delivery

On the delivery page I start with the review mix for on-time and late orders. I then check the number of reviewed orders behind each percentage and compare ratings by delivery duration. A long delivery can still arrive on time if the estimated date was far enough out. These charts address two different questions about the same order.

## How the numbers work

- **GMV** adds item prices in Brazilian reais, excluding freight. It includes all order statuses in the current selection. The separate 10% commission estimate is hypothetical.
- **Average order value** divides GMV by distinct orders. One order with three products counts once in the denominator.
- **Repeat customers** have more than one distinct order under the selected filters. I use customer_unique_id to follow a buyer across purchases.
- **Average review score** averages within each order first, so an order with several items gets the same weight as a single-item order.
- **Delivery trends** group orders by purchase date. The most recent period may still contain orders awaiting delivery.

## Running the report

The PBIX uses DirectQuery against PostgreSQL. It needs a running database for interactive use. The [setup guide](docs/setup.md) describes the expected columns and includes an alternative build from the source CSVs. The [model snapshot](docs/model.md) is readable without Power BI.

Data source — [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Source CSVs are excluded. See the dataset page for terms of use.

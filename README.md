# Retail Sales SQL Starter

A small SQLite project for practicing retail sales reporting. It uses synthetic orders and products to show how order-level and product-level metrics reconcile.

## Quick start

Run these commands from the repository root with the [SQLite command-line shell](https://sqlite.org/cli.html).

```sh
sqlite3 retail-demo.db < retail_sales.sql
sqlite3 -header -column retail-demo.db 'SELECT * FROM monthly_sales ORDER BY month;'
sqlite3 -header -column retail-demo.db 'SELECT * FROM product_performance ORDER BY revenue_cents DESC, product_id;'
```

Use a dedicated demo database. The setup script rebuilds its tables and views each time it runs.

## Reports

| View | What it shows |
| --- | --- |
| `order_totals` | Units and revenue for each completed order |
| `monthly_sales` | Completed orders, units, revenue, and average order value by month |
| `product_performance` | Units and revenue by product, including items with zero sales |

Revenue is the quantity sold multiplied by the unit price recorded on each order line. It is stored as integer cents. Cancelled orders are excluded. Taxes, refunds, shipping, and inventory costs are outside the demo.

## Verify the sample

```sql
SELECT SUM(revenue_cents) FROM monthly_sales;
SELECT SUM(revenue_cents) FROM product_performance;
```

Both queries return `21950` ($219.50) from seven completed orders. Cable clips appear in the product report with zero units and zero revenue.

## License

MIT. See [LICENSE](LICENSE).

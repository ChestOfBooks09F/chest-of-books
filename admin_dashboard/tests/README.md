# Dashboard QA checklist

Run `npm run check` and `npm run build`, start the backend, then verify:

- Signed-out view and invalid credentials.
- Customer account is rejected from the admin dashboard.
- Overview stats and recent orders load from the API.
- Book search, create, edit, and confirmed delete persist through refresh.
- Category add/delete works and an in-use category displays a helpful error.
- Customer search filters the table.
- Order search/filter and status updates appear in the customer order history.
- Responsive sidebar and horizontal table scrolling work at narrow widths.
- API offline errors and empty catalog/order states are readable.

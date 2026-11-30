# P05 numbered customers and delivery binding

Build: `p05-0.8.1`, November 27, 2026. Requested prerequisites before P06; P06 has not started.

- Customers appear as simple head/body figures at ORDER / SERVE. Each keeps a unique arrival number throughout the week, including after earlier customers leave. The first waiting customer has a yellow outline; each figure shows its requested drink.
- Queue rows, active tickets, carried cups and workbench cups show the matching customer number. The current front customer remains the single active order.
- Cups capture customer identity when retrieved. Before delivery, the engine checks the queue front, order ID, expected cup ID, customer ID and actual recipe, independently of the cached incorrect-drink flag. Rejection commits no payment or queue removal.
- Delivered cups retain `deliveredTo`; payment records include customer identity, number and actual recipe. Arrival, departure and successful preparation events include customer identity.

Validation: `npm test` passed all 59 tests. Coverage includes two queued customers requesting different drinks, teammate pickup and delivery, mismatched customer/order/cup rejection, wrong actual recipe with the incorrect flag cleared, expiry before delivery, overtime, disposal/remake, and a seven-day Agent/Agent run. An older Agent test fixture was updated to include the binding fields that real glass retrieval supplies.

Visual acceptance remains pending. The in-app browser reported connection refused before starting the preview, then timed out connecting after `npm start`. The actual local HTTP resource test passed with loopback permission. Simulated Canvas assertions verify that the customer number is drawn but do not establish screenshot acceptance.

Manual check: start a shift, wait for two arrivals, compare each figure's number/drink with its queue row, prepare the first cup, transfer it between players or workbench slots, and serve. The next customer should keep their original number and requested drink. Repeat with a wrong recipe: delivery should reject, requiring sink disposal and a fresh cup.

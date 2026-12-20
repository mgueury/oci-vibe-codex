# Mobile restaurant ordering app

After completing setup, open this exercise and start Codex.

```bash
cd ~/oci-vibe-codex/mobile
../start_codex.sh
```

Give Codex a prompt such as the one below.

> Plan a mobile-first restaurant ordering app in `site/index.html`, `site/assets/styles.css`, and `site/assets/app.js`. Show a restaurant menu with categories, item names, and prices. Let diners add items to an order, change quantities, remove items, and see the updated total. Add a review step and a confirmation screen for a simulated order. Keep the confirmation screen hidden and out of the way on initial load and throughout menu browsing, cart editing, and order review. Make sure CSS preserves its hidden state. Show it only after the diner submits the simulated order. Hide it again and clear the cart when the diner starts a new order. Keep everything in the browser and use paths relative to `index.html` for the assets. Wait for my approval before creating files.

Review the plan, then ask Codex to build it. Enter `$deploy` in Codex to publish to the private bucket from Hello World. Open the URL on its own line in the Codex success message. Verify that the menu is usable and the confirmation screen is hidden. Add two items, change a quantity, and remove an item. Verify that the total updates and that the confirmation screen stays hidden during review. Submit the simulated order and check that the confirmation appears. Start a new order and verify that the confirmation disappears and the cart is empty.

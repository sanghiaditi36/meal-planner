# Meal planner agent


## Goal
What should it do for you?
AI agent 
The user can save their preferences for breakfast, lunch and dinner in the app
The agent then suggest them meals for breakfast, lunch and dinner for 2 days acc to their preferences
The agent will confirm the meals from the users, who can ask the agent to change/remove the meal options
Once approved, the agent then look for the grocery required to prepare those dished acc to one person and send the user the final list of groceries
The user can then select the items which doesn’t have currently and want to order
The agent then compare the carts of groceries from zepto/swiggy and add the items in the cheapest cart for the user
The agent will confirm from the user- the final cart price, additional fees, delivery address and place the order 
The user can also update its preferred list with time.


## Trigger
Chat message, schedule, WhatsApp/Telegram, etc.

## Inputs
Meal preferences -breakfast, lunch and dinner

## Output
What you want back, and where (chat, Google Sheet, Notion, email)

## Actions
What it may do alone, and what needs your approval (e.g. placing orders)

## Tools and accounts
Apps to connect, and which LLM you have an API key for



UI interface-
Is it possible for the interface to be like whatsapp 
The user can access it through the chatbot interface. 
The chatbot introduce itself and asked the user to share their preferred list
-user will fill a form providing the list of breakfast, lunch and dinner
-llm will return a 2 day meal planner for breakfast, lunch and dinner options with the confirm/change button
-change button will update the options
-confirm button - agent will ask- do you want me for cart preparation?
-after confirmation- agent will compare the carts from the grocery apps and return the users the app name, the final cart price, additional fees, delivery address 
-after user confirm, agent will place the order

## Decisions
- Single user (me); side project, keep setup simple and free
- Interface: n8n built-in chat (Chat Trigger)
- LLM: free tier, Google Gemini suggested
- Trigger: starts when I open the chat and send a message
- Agent asks for diet restrictions/allergies and remembers them

## Decisions on shopping (updated 8 Dec 2026)
These replace anything above that differs.

- Interface: `chat.html`
- Zepto is for price comparison only (its fees are not included); add to cart happens on Swiggy
- The Swiggy cart changes only when I click "Add to Swiggy cart"
- I can place the order from the chat (see "Placing the order"), or check out in the app
- Swiggy and Zepto are contacted only for shopping messages
- "Add to Swiggy cart" does not contact Zepto
- Zepto searches all items in one request; Swiggy searches one item per request
- Cart changes are never retried automatically
- Swiggy search results are shortened before the AI sees them: sold-out sizes removed, first 10 products kept (so the cheapest on Swiggy is not guaranteed)

### How the final item is chosen (in this order)
1. Never break my diet restrictions/allergies
2. Same thing I asked for, plain version unless I say otherwise (raw peanuts, not salted)
3. Healthiest option (judged from the product name; no nutrition data is checked)
4. Pack size suited to one person, similar on both apps
5. Lowest price per kg or piece; promoted products get no preference

If there is no close match, say so and leave the item out of both totals.

### Delivery address
- I pick it once and it is saved; the address list is not fetched again
- It is fetched again only if I click "Change address" or ask for it
- The apps don't share the address currently set in them, so if I change it there I must change it here too

### Standing instruction
- Record new decisions in this file as they are made

### Availability messages (8 Dec 2026)
- The chat may say an app doesn't deliver or has no match only if that app actually answered that
- Sold-out items on Swiggy are reported as "sold out", not "no match"

### Meal suggestions (8 Dec 2026)
- Name the exact dish (e.g. "Roti with bhindi masala"), never just a category like "sabji"
- When I ask for a change or something else, the agent picks the replacement itself; it asks nothing about what I want to eat, and uses my dish if I name one

### Speed (8 Dec 2026)
- "Add to Swiggy cart" uses fixed steps, no AI: it adds exactly the products saved by the last comparison
- Nothing is added if that comparison saved no products or is over 30 minutes old
- My saved preferences are handed to the meal planner with each message, so it doesn't spend an AI call reading them

### Retries and limits (8 Dec 2026)
- "Try again" or "retry" in the chat repeats my last request
- It does not repeat "Add to Swiggy cart"; I click the button for that
- The meal planner stops after 5 AI calls for one message

### When Swiggy is unavailable (8 Dec 2026)
- If Swiggy can't be reached during a comparison, still show Zepto prices, clearly marked "Zepto prices only"
- No "Add to Swiggy cart" button on such a reply

### Look (8 Dec 2026)
- Chat page has a food theme: green and orange, a header, and a doodle background built into the page (nothing loaded from the internet)
- While waiting, the chat says what it is doing (e.g. "Preparing delicious meal recommendations…") instead of "Thinking…"

### Placing the order (8 Dec 2026)
- "Place order" appears after items are added to the Swiggy cart; it only shows the order (items, fees, total, address)
- The order is sent only when I then click "Confirm order (Cash on Delivery)"
- Cash on Delivery only
- A confirmation works once and expires in 5 minutes; if the cart, total or address changed, nothing is ordered
- An order is never retried automatically; no AI agent can place one
- Only I test or use the ordering step. Claude never runs it or places an order

### Grocery list (8 Dec 2026)
- No separate "Save shopping list" button; clicking "Compare carts" saves the ticked items and then compares
- No empty message above the grocery list

### Readable replies (9 Dec 2026)
- Food emoji as item pictures, no product photos
- Meal plan shown as one card per day, comparison and cart bill as rows
- Grocery list split into Breakfast, Lunch and Dinner (with dish names), plus a "Common groceries" section for items used in more than one meal; each item listed once
- A comparison price is highlighted as cheaper only when both packs are the same size
- Greeting keeps the question and the two buttons but no longer lists my preferences
- Order review and order result screens are unchanged

### Shorter grocery list (9 Dec 2026)
- Each meal and the common items are a closed card showing the item names; I open a card to tick items
- Salt, oil, ghee, water and everyday spices are left out; only dish-specific ones (e.g. rajma masala) are listed

### Horizontal list, exact vegetables, price table (9 Dec 2026)
- Grocery categories sit side by side; tapping one shows its items below
- Never "sabji" or "mixed vegetables": the exact vegetables are named in the plan and the list
- Comparison says "Delivering to your Home" (the chosen address is saved as Home), not the full address
- Comparison shows mainly the price of each item per app, with pack size in small text; product name on hover
- The cart bill and order review still show the full address

### LLM through OpenRouter (9 Dec 2026)
- Use OpenRouter so I can switch and try other models quickly (replaced Gemini)
- The model is whatever I set in n8n's OpenRouter node (currently openai/gpt-4.1-mini); Claude does not change it
- Prefer fixed steps (page code or Code nodes) over trusting the model to follow instructions

### Preferences view (9 Dec 2026)
- Saved preferences shown as Breakfast, Lunch and Dinner cards with emojis, restrictions below
- Closing question is just "What would you like to change?"; no repeating of categories

## Repeated grocery items (9 Dec 2026)
- The chat page itself merges an item listed under two meals into Common groceries and adds up the quantities, so this does not depend on the AI model

## Address question (9 Dec 2026)
- The page asks for the delivery address in one fixed line, "Choose a delivery address:", and removes any other wording asking the same; never repeated
- Other information in the reply (e.g. "The Zepto call failed.") is kept

## Searching for bread (9 Dec 2026)
- Search the apps for "Bread", not "Bread slices"; check all results before saying no match

## No Swiggy items (9 Dec 2026)
- Don't show "Add to Swiggy cart" when no item can be ordered on Swiggy

## Comparison by item (9 Dec 2026)
- Show each item on its own card: name, then Zepto price, then Swiggy price (replaces the price table)
- After choosing an address, the reply must show the comparison itself, not just a note that it was saved (a fixed step recovers it if the AI only sends a summary)

## Swiggy and Zepto addresses (9 Dec 2026)
- Swiggy and Zepto have different address IDs; one app's ID is never used for the other
- A "Zepto search" step selects the saved Zepto address itself before every Zepto search; the AI never passes an address to Zepto
- Zepto prices are shown only if Zepto confirmed the address in that reply; otherwise Zepto shows "not available" and the totals leave it out
- The reply says which address the Zepto prices are for ("Zepto prices are for: ..."); Swiggy uses the saved Home address
- If the saved Zepto address is wrong, I send "Change address"

## Logins and accounts (9 Dec 2026)
- Swiggy uses the new credential I added in n8n (the old one stopped working); Zepto and Swiggy log in with OTP on their own pages only
- API keys, passwords and OTPs are never pasted into the chat or this file
- Address IDs are never shown to me

## Working rules for Claude (9 Dec 2026)
- Never place an order or run any part of the order steps, not even with test data; never call checkout, create_order or payment tools
- Claude does not change the Swiggy cart; only my "Add to Swiggy cart" click does
- Contact Swiggy and Zepto only when needed
- After changing the workflow, I refresh n8n and click Publish (also for the Swiggy and Zepto search steps)
- Replies must be readable and must not repeat lines
- Idea not approved, not built: making the grocery list without the AI

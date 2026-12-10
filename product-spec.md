# Meal Planner: Product Spec
*Personal side project, single user. Runs locally. Last updated 9 Dec 2026. Decisions log: `brief.md`.*

## 1. Problem
Deciding what to eat for the next few days, working out what to buy for one person, and finding the cheapest quick-commerce basket are three chores done in three places. Each takes effort, and the result is often unhealthy or wasteful (family-size packs, forgotten items, overpaying).

**Goal:** go from "what should I eat?" to a ready Swiggy cart in one chat, in a few minutes, with me approving every step that spends money.

**Not in scope:** multiple users, family-size planning, calorie or nutrition tracking, paying online, adding to the Zepto cart, scheduling or reminders.

## 2. Use cases
| # | I want to... | What happens |
|---|---|---|
| 1 | Save and update what I like for breakfast, lunch and dinner, and my restrictions or allergies | Stored once, handed to the planner with every message |
| 2 | Get a 2-day meal plan | Exact dishes (e.g. "Roti with bhindi masala"), one card per day. I confirm, or ask to change; the agent picks the replacement itself |
| 3 | Get a grocery list for one person | Grouped by meal plus "Common groceries"; repeated items merged; salt, oil and everyday spices left out |
| 4 | Tick only what I'm missing | Ticked items go straight into the comparison |
| 5 | Compare Swiggy and Zepto | One card per item with both prices; healthiest suitable product chosen; "cheaper" only when pack sizes match |
| 6 | Fill my Swiggy cart | One click on "Add to Swiggy cart"; exactly the compared products are added |
| 7 | Review and order | Items, fees, total and address shown first; Cash on Delivery only, after a second explicit click |

## 3. Principles
- **I stay in control.** Cart changes need my click. An order needs two (Place order, then Confirm). The AI cannot pay or order.
- **Never invent.** Prices, fees and availability come only from the apps. Zepto prices appear only if Zepto confirmed the delivery address.
- **Readable.** Cards and rows instead of walls of text; each question asked once.
- **Fixed steps where it matters.** Anything involving money runs as fixed steps, not AI judgement.
- **Healthiest first** when choosing between products, after restrictions and exact match.

## 4. Workflow design
```
chat.html  ->  n8n chat endpoint  ->  routes by message
```
| Message | Route | Who does it |
|---|---|---|
| Plan meals, change meals, preferences | **Meal Planner Agent** (AI) | Saves the approved plan and the grocery list |
| Compare carts, "Change address" | **Cart Agent** (AI) with Swiggy search, Zepto search and address tools | Saves delivery address and the Swiggy products it matched |
| "Add to Swiggy cart" | Fixed steps, no AI | Adds the saved products, reads back the bill |
| "Place order", "Confirm order" | Fixed steps, no AI | Review, then one-time confirmation, recheck, checkout |

Fallbacks: if Swiggy is unreachable, a **Zepto Agent** shows Zepto-only prices (no cart button). If the AI replies with only a summary, a fixed step recovers the comparison it wrote.

Typical journey: *preferences -> plan -> confirm -> grocery list -> tick items -> choose address (once) -> comparison -> Add to Swiggy cart -> review -> confirm order.*

## 5. Tools
| Need | Tool |
|---|---|
| Automation and agents | n8n 2.50.8, local |
| Language model | OpenRouter (currently `openai/gpt-4.1-mini`, switchable in n8n) |
| Interface | `chat.html`, a single local page, no outside resources |
| Ordering and cart | Swiggy Instamart MCP (OAuth) |
| Price comparison only | Zepto MCP (OAuth) |
| Storage | n8n data table `meal_preferences` |

## 6. Technical spec
**Stored keys:** breakfast, lunch, dinner, restrictions, approved_plan, shopping_list, delivery_address, swiggy_cart, pending_order.

**Addresses:** chosen once and saved as "Home" with a separate ID per app (the apps use different IDs). A "Zepto search" step selects the saved Zepto address itself before every search, and the reply says which address Zepto prices are for. IDs are never shown.

**Search:** Zepto gets all items in one request; Swiggy one item per request through a sub-workflow, trimmed to 10 in-stock products (so the cheapest Swiggy product isn't guaranteed).

**Safety limits**
- The cart is added only from the last comparison's saved products, and not if it is older than 30 minutes or empty.
- An order confirmation works once, expires in 5 minutes, and nothing is ordered if the cart, total or address changed.
- Cart changes and orders are never retried automatically.
- Meal planner is capped at 5 AI calls per message.
- Secrets live only in n8n; none are in the chat or the docs.

**Speed:** saved preferences are attached to each message so the planner doesn't read them with an AI call.

## 7. Impact and metrics
**Time saved (assumption, to be measured):** manual 30 min vs this app 5 min = **25 min saved per round (83% less)**. At two rounds a week that is about 50 min a week.

**Measured from n8n run logs (end-to-end time per chat message, not TTFT):**
| Model | Runs | Median | Average |
|---|---|---|---|
| Gemini flash-lite (first) | 98 | 8.7 s | 13.6 s |
| OpenAI gpt-4.1-mini (now) | 25 | 4.1 s | 7.4 s |

About 2x faster at the median. Comparison messages, which call Swiggy and Zepto, take longer (about 17 s average). **TTFT is not measured:** n8n does not log it, so no TTFT figure is claimed. To get one, time the first streamed token from OpenRouter.

**Improved over time**
| Area | Before | Now |
|---|---|---|
| Message speed | median 8.7 s | median 4.1 s |
| Planner AI calls | uncapped | max 5 per message |
| Preferences | read by an AI call | attached to the message |
| Address handling | chosen by AI, wrong-app ID used once | fixed step, per-app ID, address shown |
| Repeated lines and questions | frequent | fixed by page code and a recovery step |
| Cart and order | AI-driven | fixed steps, 30 min cart limit, single-use confirmation |

**Accuracy:** not measured yet. Proposed: out of 10 comparison runs, count items with the right dish ingredient, correct pack-size match and correct price. Target 90%+.

**Targets:** plan to cart in 5 min; no wrong-address or error messages; cart total equals the comparison; no surprise fees at review.

## 8. Risks and open questions
| Risk | Handling |
|---|---|
| The AI ignores instructions (it has repeated questions and used the wrong app's ID) | Move the step to page code or fixed nodes (done for addresses, cart, order) |
| Swiggy rate limits or Zepto errors | Say the call failed; show the other app |
| "Healthiest" is judged from product names only | Stated as such; no nutrition claims |
| Zepto address pincode differs from Swiggy's | I verify once; "Change address" fixes it |
| Open: make the grocery list without the AI for speed and consistency | Not approved |

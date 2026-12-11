# Meal Planner Agent

A personal AI agent that takes you from "what should I eat?" to a ready Swiggy cart in one chat. It plans two days of meals, builds a grocery list for one person, compares prices on Swiggy Instamart and Zepto, fills the Swiggy cart, and, only after your explicit confirmation, places the order (Cash on Delivery).

Built as a side project. It runs locally on n8n.

## Why
Planning meals, working out groceries and comparing quick-commerce prices are three chores done in three places. Assuming about 30 minutes by hand versus about 5 minutes with this agent, that is roughly 25 minutes saved per round. These figures are an assumption, not yet measured.

## What it does
1. Saves your breakfast, lunch and dinner preferences and restrictions.
2. Suggests 2 days of meals with exact dish names. You confirm or ask for changes.
3. Creates a grocery list for one person, grouped by meal. You tick what you already have.
4. Compares Swiggy and Zepto item by item, choosing the healthiest suitable product.
5. Adds the compared products to your Swiggy cart with one click.
6. Shows items, fees, total and address, then places the order only after two explicit clicks.

## How it works
```
chat.html -> n8n chat endpoint -> routes by message
```
| Message | Handled by |
|---|---|
| Plan or change meals, preferences | Meal Planner Agent (AI) |
| Compare carts, change address | Cart Agent (AI) with Swiggy and Zepto search |
| Add to Swiggy cart | Fixed steps, no AI |
| Place order, Confirm order | Fixed steps, no AI |

Anything involving money runs as fixed steps rather than AI judgement. If Swiggy is unreachable, a Zepto Agent shows Zepto-only prices.

## Safety
- Cart changes need your click; an order needs two (Place order, then Confirm).
- The cart is built only from the last comparison and not if it is older than 30 minutes.
- Order confirmation works once and expires in 5 minutes.
- Nothing is retried automatically.
- Zepto is used for price comparison only.
- Secrets and credentials live only in n8n, never in this repo.

## Tech
- n8n (local), OpenRouter for the language model (currently `openai/gpt-4.1-mini`)
- Swiggy Instamart MCP and Zepto MCP
- `chat.html`, a single local chat page
- n8n data table `meal_preferences` for saved preferences, plan, list, address and cart

## Files
| File | Purpose |
|---|---|
| `product-spec.md` | Product spec: problem, use cases, workflow, metrics, risks |
| `brief.md` | Running log of project decisions |
| `Meal_Planner_Agent.docx` | Project write-up |
| `chat.html` | Chat interface |
| `workflow.json` | Main n8n workflow |
| `workflow.swiggy-search.json`, `zepto-search.json` | Search sub-workflows |
| `start.sh` | Starts n8n locally |

## Running it
1. Start n8n with `./start.sh`.
2. In n8n, import the three workflow files, add your own OpenRouter, Swiggy and Zepto credentials, and publish the workflows.
3. Open `chat.html` in your browser.

Credentials are not included in this repo and must be set up in your own n8n.

## Status
Working end to end except for a live re-check of the Zepto address fix. Model time-to-first-token and answer accuracy are not yet measured. See `product-spec.md` for the open questions.

// Test questions for BWL. The format is described at parseQuestions.
const bwlQuestions = r'''
# 6.1.1
? A firm uses profits it kept in the company. What kind of financing is that?
+ Internal financing
- External equity
- External debt
- Leasing
! New money from investors or banks would come from outside.

# 6.1.1
? What does a lender normally receive?
+ Interest and repayment
- A share of ownership
- A vote in the firm
- Nothing if the profit is small
! Owners of equity get what is left over, lenders have a contract.

# 6.1.2
? Why is it risky to finance a building with very short-term debt?
+ The loan must be renewed long before the building has paid off
- Short-term loans are forbidden for buildings
- The building loses its value at once
- Short-term debt counts as equity
! This is refinancing risk. The duration of the money should fit the asset.

# 6.2.1
? An investment of €30,000 brings €6,000 per year. After how many years is it paid back?
= 5 | 5 years | five
! 30,000 ÷ 6,000 = 5.

# 6.2.2
? What does the simple payback method ignore?
+ Cash flows after the payback time
- The initial investment
- The yearly cash flows before payback
- Everything except profit
! It also ignores the time value of money.

# 6.3.1
? €1,210 arrive in two years. What is the present value at 10 % in euros?
@ two_years
= 1000
! 1,210 ÷ 1.1² = 1,000.

# 6.3.1
? What does a positive net present value mean?
+ The investment earns more than the discount rate
- The investment has no risk
- The payback time is under one year
- The firm needs no loan
! This holds only if the forecast cash flows are right.

# 6.3.2
? What is the internal rate of return?
+ The discount rate at which the net present value is zero
- The interest rate of the bank loan
- The profit divided by sales
- The rate of inflation
! It can be compared with the required return.

# 6.4.2
? Monthly receipts are €10,000 and payments are €9,000. Receipts fall by 20 %. What is the new monthly result?
+ −€1,000
- €800
- €1,000
- −€2,000
! Receipts drop to 8,000, and 8,000 − 9,000 = −1,000.

# 6.4.2
? What does a sensitivity analysis do?
+ It changes one assumption and looks at the effect
- It changes everything at once
- It predicts the exact future
- It checks the bookkeeping
! Changing several connected assumptions is a scenario analysis.

# 7.1.1
? What should you avoid at the start of a brainstorming session?
+ Criticising ideas
- Unusual ideas
- Building on ideas of others
- Collecting many ideas
! Evaluation comes later, because early criticism stops unusual ideas.

# 7.1.2
? A morphological box has 4 materials, 3 shapes and 2 colours. How many combinations are there?
@ morphological
= 24
! 4 × 3 × 2 = 24.

# 7.1.1
? What is brainwriting?
+ Everyone writes down ideas before sharing them
- One person writes the business plan
- Ideas are copied from nature
- Ideas are rated with points
! Taking ideas from nature is called bionics.

# 7.2.1
? What is a prototype for?
+ Learning cheaply whether assumptions hold
- Selling as many units as possible
- Proving that the business will be profitable
- Replacing talks with users
! Good tests can also send the team back to an earlier step.

# 7.2.1
? What comes first in design thinking?
+ Understanding the problem and the users
- Building the final product
- Choosing the price
- Starting the advertising
! Ideas, prototypes and tests follow, often in several rounds.

# 7.3.1
? How many blocks does the Business Model Canvas have?
= 9 | nine
! They cover customers, value, activities and money.

# 7.3.1
? Which block of the Canvas describes why customers choose the offer?
+ Value propositions
- Channels
- Key partnerships
- Cost structure
! Channels describe how the offer reaches the customers.

# 7.4.1
? In a SWOT analysis, what is a growing market?
+ An opportunity
- A strength
- A weakness
- A threat
! It comes from outside the firm and helps it.

# 7.4.1
? Which two parts of SWOT are inside the firm?
+ Strengths and weaknesses
- Opportunities and threats
- Strengths and opportunities
- Weaknesses and threats
! Opportunities and threats come from the environment.

# 7.4.2
? What does a pitch not replace?
+ Evidence that the idea is feasible
- A description of the problem
- The presentation of the team
- The request for a next step
! A persuasive talk is no proof that the business works.

# 8.1.2
? A factory uses robots to make the same product more cheaply. What kind of innovation is that for the factory?
+ A process innovation
- A product innovation
- An invention
- An imitation of a product
! What it sells stays the same, only the way of making it changes.

# 8.1.2
? What is an incremental innovation?
+ A small improvement of something established
- A completely new technology
- A copy of a competitor's product
- An idea that is never used
! Large changes are called radical.

# 8.1.2
? A firm adopts a method that another firm introduced. What is that called?
+ Imitation
- Invention
- Radical innovation
- Exploration
! The method is adopted or adapted, not newly found.

# 8.2.1
? How does performance develop along an S-curve?
+ Slowly, then fast, then slowly again
- Fast, then slowly, then fast again
- Evenly all the time
- It falls from the start
! Near the technical limit, more effort brings only little improvement.

# 8.2.2
? What does the hype cycle describe?
+ Expectations about a technology
- The physical performance of a technology
- The profit of a firm
- The number of patents
! Enthusiasm is followed by disappointment and later by realistic use.

# 8.2.1
? A mature technology improves by only 1 % despite heavy investment. What does the S-curve suggest?
+ It is close to its limit
- It is at its very beginning
- It will soon improve very fast
- It has no customers
! This is a good moment to look at a newer technology.

# 8.3.1
? Why do firms drop most ideas during the innovation process?
+ To put large investments only into tested ideas
- Because ideas are forbidden after the start
- Because every idea fails
- To save the cost of patents
! Early ideas are cheap, later stages are expensive.

# 8.3.1
? What does exploitation mean in innovation management?
+ Using and improving existing abilities
- Looking for uncertain new opportunities
- Underpaying employees
- Selling the company
! The search for new opportunities is called exploration.

# 8.4.1
? Employees can use a new scanner but refuse to. What kind of barrier is that?
+ A lack of willingness
- A lack of knowledge
- A technical limit
- A lack of capital
! Training alone will not help here. Involving the employees may.

# 8.4.2
? What helps best against a lack of knowledge?
+ Training
- A higher target
- A new slogan
- Less information
! People need to learn how the new method works.

# 9.1.2
? What does ABC analysis sort items by?
+ Their yearly consumption value
- Their name
- How predictable the demand is
- Their size
! The value is quantity times unit price. Predictability is the topic of XYZ analysis.

# 9.1.2
? A firm uses 200 filters per year at €15 each. What is the yearly consumption value in euros?
= 3000
! 200 × 15 = 3,000.

# 9.1.2
? What does a Z item mean in XYZ analysis?
+ Its demand is irregular
- Its demand is stable
- It is very expensive
- It is out of stock
! X stands for stable demand, Y for variable or seasonal demand.

# 9.2.1
? Daily demand is 15, delivery takes 4 days and the safety stock is 20. What is the reorder point?
= 80
! 15 × 4 + 20 = 80.

# 9.2.1
? Yearly demand is 800, an order costs €25 and holding one unit costs €4 per year. What is the best order quantity $Q^{*} = \sqrt{2DS/H}$?
= 100
! 2 · 800 · 25 ÷ 4 = 10,000, and the square root is 100.

# 9.2.2
? What starts production or delivery in a pull system?
+ Actual demand
- A sales forecast
- A fixed calendar date
- An empty bank account
! A push system plans from forecasts.

# 9.3.2
? Three stations in a line can handle 70, 40 and 55 units per hour. What is the capacity of the line per hour?
@ stations
= 40
! The slowest station is the bottleneck.

# 9.3.2
? In the line with 70, 40 and 55 units per hour, the middle station is improved to 60. What is the new capacity?
@ stations_improved
= 55
! Now the station with 55 is the bottleneck.

# 9.4.1
? 150 products need 4 parts each. 200 parts are in stock and 100 are ordered. How many parts are still needed?
= 300
! 600 − 200 − 100 = 300.

# 9.4.1
? What does material requirements planning use to find the needed parts?
+ The bill of materials
- The balance sheet
- The income statement
- The supplier's price list
! It lists which parts, and how many, each product contains.
''';

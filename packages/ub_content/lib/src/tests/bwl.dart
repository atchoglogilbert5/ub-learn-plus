// Test questions for BWL. The format is described at parseQuestions.
const bwlQuestions = r'''
# 1.1.2
? What does the minimum principle say?
+ Reach a given goal with the least resources
- Get the greatest result from a given budget
- Use as few workers as possible
- Produce as little as possible
! With a fixed budget and the greatest result it would be the maximum principle.

# 1.1.2
? 300 loaves are baked in 50 labour hours. How many loaves per hour is that?
= 6
! Labour productivity is output divided by labour hours: 300 ÷ 50 = 6.

# 1.1.2
? A process is very productive. Is it therefore profitable?
+ No, its output may have little market value
- Yes, always
- Yes, if it uses few workers
- No, productive processes always make a loss
! Productivity compares quantities. Profitability also needs prices and costs.

# 1.1.3
? What does the production-factor approach (produktionsfaktororientierte BWL) design?
+ The combination of production factors in firms
- Decision models for firms
- The rules for exchange between economic agents
- Feedback loops between firms and households
! In German: Gestaltung der Kombination von Produktionsfaktoren in Betrieben.

# 1.1.4
? Which approach develops decision models (Entscheidungsmodelle)?
+ The decision-oriented approach (entscheidungsorientiert)
- The production-factor approach (produktionsfaktororientiert)
- The systems approach (systemorientiert)
- The institutional approach (institutionenökonomieorientiert)
! They are made for the decisions that firms have to make.

# 1.1.5
? The systems approach (systemorientierte BWL) develops cybernetic systems. What do they show?
+ Feedback loops (Regelkreise) in and between firms and households
- The best combination of production factors
- The rules for exchange between economic agents
- The goal and the alternatives of one decision
! Both are part of it: the loops inside firms and households and the loops between them.

# 1.1.6
? What does the institutional approach (institutionenökonomieorientierte BWL) design?
+ The framework for exchange (Tauschprozesse) between economic agents
- The combination of production factors in firms
- Decision models for firms
- Feedback loops inside a household
! In German: Gestaltung des institutionellen Rahmens von Tauschprozessen zwischen den Wirtschaftssubjekten.

# 1.2.1
? A shop sells goods on credit. What does it record at the time of the sale?
+ Revenue and a receivable
- Only a receipt of cash
- Nothing until the customer pays
- An expense and a liability
! The later payment turns the receivable into cash and is not counted as revenue again.

# 1.3.1
? Which thinker is linked to "creative destruction"?
+ Schumpeter
- Kirzner
- Knight
- De Bono
! New products and processes displace old ones. Kirzner stresses alertness to overlooked opportunities.

# 1.3.1
? A shop owner notices a local need that nobody serves yet. Whose idea of entrepreneurship fits best?
+ Kirzner
- Schumpeter
- Knight
- Nash
! The owner discovers a gap in an existing market instead of inventing something new.

# 1.3.1
? How does Knight distinguish risk from uncertainty?
+ Risk can be measured with probabilities, uncertainty cannot
- Risk is always small, uncertainty is large
- Risk concerns firms, uncertainty concerns households
- There is no difference
! With uncertainty, no reliable probabilities are known.

# 1.4.2
? What is liquidity?
+ Being able to pay obligations when they are due
- Making a profit
- Having more assets than last year
- Having no debt
! A firm can be profitable and still run out of cash.

# 1.4.2
? Goods worth €9,000 are sold on credit, costs of €5,000 are paid in cash. The firm starts with €2,000 cash. How much cash does it have before customers pay?
+ −€3,000
- €6,000
- €4,000
- €2,000
! €2,000 − €5,000 = −€3,000. The profit of €4,000 has not arrived as cash yet.

# 1.4.2
? Why can growth lead to a shortage of cash?
+ Inventory and unpaid invoices must be financed first
- Growing firms sell less
- Growth always means losses
- Taxes fall when sales rise
! Money is tied up before the customers pay.

# 2.1.1
? What turns an invention into an innovation?
+ Its successful use or sale
- A patent
- A larger laboratory
- Its spread to all users
! The spread through users is called diffusion.

# 2.1.1
? A new pump is developed in 2021, first sold in 2024 and used by most farms in 2032. Which year marks the innovation?
@ pump_years
= 2024
! 2021 is the invention, and 2032 stands for diffusion.

# 2.1.2
? What is a disruptive change?
+ It reorganises an existing market
- It improves a product a little every year
- It stops a machine for some time
- It lowers the price for a week
! Gradual improvement is called incremental.

# 2.2.1
? What was typical of the second industrial revolution?
+ Electricity and assembly lines
- Steam power and the first factories
- Computers and automation
- Connected machines and sensors
! Mass production with standardised steps lowered unit costs.

# 2.2.2
? Which industrial revolution brought electronics and computing into production?
= 3 | third | the third | third industrial revolution | 3rd
! The third one made information processing and automatic control possible.

# 2.3.1
? What is at the centre of Industry 4.0?
+ Connected machines and data
- Steam engines
- Cheap manual labour
- The first assembly lines
! Cyber-physical systems link machines, sensors and planning.

# 2.3.2
? An avoided breakdown saves €5,000. Monitoring and maintenance cost €1,200. What is the net benefit in euros?
= 3800
! 5,000 − 1,200 = 3,800.

# 2.4.1
? Scanning paper invoices into files is an example of what?
+ Digitisation
- Digital transformation
- Diffusion
- Mass customisation
! Analogue information becomes digital. Digitalisation improves processes, and digital transformation changes the whole organisation.

# 2.4.2
? Who usually keeps the maintenance risk in a product-as-a-service model?
+ The supplier
- The customer
- The bank
- The state
! The customer pays for use. The supplier earns only while the machine works.

# 2.4.2
? A machine is leased for €200 per month for three years. What is the total of the payments in euros?
= 7200
! 200 × 36 months = 7,200.

# 3.1.2
? Which legal form is a corporation (Kapitalgesellschaft)?
+ GmbH
- OHG
- GbR
- KG
! GbR, OHG and KG are partnerships.

# 3.1.2
? What is generally true of the owners of a GmbH?
+ Their liability is limited to the invested capital
- They are liable with all their private assets
- They must all work in the firm
- They pay no taxes
! The company is a separate legal entity. There are exceptions, for example after breaches of duty.

# 3.1.2
? What is special about a KG?
+ General and limited partners have different liability
- It has only one owner
- It issues shares on the stock market
- Nobody is liable
! The general partner is fully liable, the limited partner only up to the agreed contribution.

# 3.2.1
? What distinguishes a tax from a fee?
+ A tax does not buy a specific service in return
- A tax is always smaller
- A fee is paid only by firms
- A fee is voluntary
! A fee is connected to a certain service, for example issuing a passport.

# 3.2.2
? A shop raises its prices because of a new tax. Who bears the part that is passed on?
+ The buyers
- The shop
- The tax office
- Nobody
! The shop still transfers the money, but the economic burden lies with the buyers.

# 3.3.2
? The first €10,000 are tax-free, everything above is taxed at 20 %. How much tax is due on €25,000, in euros?
@ tax_free
= 3000
! Only €15,000 are taxed: 0.20 × 15,000 = 3,000.

# 3.3.1
? €6,000 of tax is due on an income of €30,000. What is the average tax rate in percent?
= 20
! 6,000 ÷ 30,000 = 0.20.

# 3.3.1
? You move into a higher tax bracket in a progressive tariff. What is taxed at the new rate?
+ Only the income above the boundary
- The whole income
- Only the income below the boundary
- Nothing until next year
! The marginal rate rises, but earlier income keeps its lower rate.

# 3.3.2
? What is the difference between a Freibetrag and a Freigrenze?
+ Above a Freigrenze the whole amount can become taxable
- Above a Freibetrag the whole amount becomes taxable
- A Freigrenze applies only to companies
- There is none
! A Freibetrag is always deducted, no matter how high the income is.

# 3.4.1
? Which tax is paid on the profits of a corporation?
+ Körperschaftsteuer
- Einkommensteuer
- Only the wage tax
- None, because corporations are tax-free
! Einkommensteuer concerns natural persons. Gewerbesteuer comes on top for businesses.

# 4.1.2
? A division earns €30,000 on sales of €300,000 with €150,000 capital. What is its return on investment in percent?
= 20
! Margin 10 % times capital turnover 2 gives 20 %.

# 4.1.2
? What does control compare in controlling?
+ Actual results with targets
- Employees with each other
- Assets with liabilities
- Prices with taxes
! The aim is to find reasons for deviations, not to blame someone.

# 4.2.1
? What does a balance sheet show?
+ Assets and financing on one date
- Revenues and expenses of one year
- Cash flows of one month
- The plan for next year
! The income statement covers a period, the balance sheet a single date.

# 4.2.1
? A firm has assets of €80,000 and liabilities of €30,000. How high is its equity in euros?
@ balance
= 50000
! Equity = assets − liabilities.

# 4.2.2
? A firm buys a machine for cash. What happens to the balance total?
+ It stays the same
- It rises
- It falls
- It becomes zero
! Cash falls and equipment rises by the same amount. This is an asset swap.

# 4.2.2
? A firm takes out a loan of €10,000. What happens to the balance total?
+ It rises by €10,000
- It falls by €10,000
- It stays the same
- It rises by €20,000
! Cash and liabilities both increase, so both sides grow equally.

# 4.3.2
? A machine costs €15,000 and lasts five years without residual value. What is the yearly straight-line depreciation in euros?
= 3000
! 15,000 ÷ 5 = 3,000.

# 4.3.1
? Revenue is €20,000, other expenses are €12,000 and depreciation is €3,000. What is the profit in euros?
@ profit
= 5000
! Depreciation is an expense too: 20,000 − 12,000 − 3,000 = 5,000.

# 4.4.1
? Buying a machine belongs to which part of the cash flow statement?
+ Investing activities
- Operating activities
- Financing activities
- None
! Loans and repayments are financing, wages and customer payments are operating.

# 4.4.1
? Opening cash is €5,000. Operating flow is +€8,000, investing −€6,000, financing +€2,000. What is the closing cash in euros?
@ cash
= 9000
! 5,000 + 8,000 − 6,000 + 2,000 = 9,000.

# 5.1.2
? Which costs stay constant within a certain output range?
+ Fixed costs
- Variable costs
- Direct costs
- Material costs
! Rent is a typical example. Per unit it gets smaller as output grows.

# 5.1.2
? Flour in a bakery is which kind of cost?
+ Direct and variable
- Direct and fixed
- Indirect and fixed
- Indirect and variable
! It can be traced to each loaf and grows with the number of loaves.

# 5.2.2
? Overhead is €20,000 and direct labour cost is €80,000. What is the overhead rate in percent?
= 25
! 20,000 ÷ 80,000 = 0.25.

# 5.2.1
? What does cost-centre accounting answer?
+ Where costs arise
- What was consumed
- For which product costs arise
- When costs are paid
! Cost types say what, cost objects say for which product.

# 5.3.1
? 100 basic units (weight 1) and 50 deluxe units (weight 2) share costs of €8,000. What does one basic unit cost in euros?
= 40
! Equivalent units: 100 + 100 = 200, and 8,000 ÷ 200 = 40.

# 5.3.1
? What does activity-based costing use to assign overhead?
+ Activities such as orders and setups
- Only the number of units
- The selling price
- The size of the firm
! That way, complex products with many setups carry their real share.

# 5.4.1
? The price is €30, the variable unit cost is €18 and the fixed costs are €2,400. How many units does the firm need to break even?
= 200
! The contribution per unit is 12, and 2,400 ÷ 12 = 200.

# 5.4.1
? The contribution per unit is €10 and the fixed costs are €2,000. What is the profit at 250 units in euros?
= 500
! 250 × 10 − 2,000 = 500.

# 5.4.2
? €5,000 were already spent on a failed test and cannot be recovered. How should they affect the next decision?
+ Not at all
- They must be earned back first
- They count as future costs
- They make the project cheaper
! These are sunk costs. Only costs that change with the decision matter.

# 5.5.1
? 500 parts can be made for €8 variable cost each or bought for €9 each. €1,000 of fixed costs disappear if they are bought. What is cheaper?
+ Buying, by €500
- Making, by €500
- Making, by €1,000
- Both cost the same
! Making costs 4,000 + 1,000 = 5,000. Buying costs 4,500.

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

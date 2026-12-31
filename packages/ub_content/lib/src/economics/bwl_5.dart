import '../figure.dart';
import '../figure_kinds.dart';
import '../script.dart';

final bwl5 = lecture(5, 'Internal accounting', r'''
= 4 | Internal accounting | Interne Unternehmensrechnung
- Internal accounting supplies values and quantities to guide operations (Leistungserstellung). Its readers include supervisory bodies, directors, managers and employees.
---
A shift leader needs both the number of bicycles built and what they cost.

= 5 | Costs and output | Kosten und Leistung
- Costs (Kosten) measure resources used in ordinary operations for the period. Output (Leistung) measures what the business makes, sells or provides in that period. Both serve a specific calculation.
---
Wood used this month counts as a cost. The tables made from it count as output even if they are still in stock.

= 6 | Two sources of information | Kurze Abgrenzung
- Cost accounting (Kostenrechnung) calculates product costs, results and future scenarios. It helps departments decide and check. Full and partial costing can use actual, normal or planned costs (Ist-, Normal- und Plankosten). Operating statistics (Betriebsstatistik) support management and all departments.
---
A workshop can compare the hours it planned with the hours recorded for each job.

= 7 | Tracing costs | Kostenrechnung - Vorgehen
- Start with basic costs (Grundkosten) from external accounts and include internal adjustments such as calculated depreciation and interest. Identify cost types. Assign direct costs to products and distribute overhead via cost centres, the allocation sheet (BAB) and costing rates.
---
Trace a bicycle frame straight to a bike. Share the cost of the assembly hall among the bikes that use it.

= 8 | Three questions about costs | Kosten- und Leistungsrechnung in a nutshell
- Cost type (Kostenart) asks what was used. Cost centre (Kostenstelle) asks where. Cost object (Kostenträger) asks what the work was for. Only indirect costs need the extra step through cost centres.
---
Electricity is the type, assembly is the centre and a bike is the object.

= 9 | Materials and staff | Kostenartenrechnung
- Classify costs as direct or indirect and fixed or variable. Raw materials and goods are direct. Auxiliary materials and operating supplies are overhead. Use purchase or replacement values. Measure use by inventory, continuous records or working backwards from output. Production wages are direct. Support wages, salaries and extra staff costs are overhead. Include an imputed owner's wage (kalkulatorischer Unternehmerlohn).
---
A worker logs time on a specific order. A supervisor helps many orders, so the firm shares the supervisor's salary.

= 10 | Direct costs and overhead | Kostenartenrechnung
- Evidence lets you assign a direct cost (Einzelkosten) clearly and economically to one object. If this is impossible or too costly, allocate overhead (Gemeinkosten) using a rule or key (Schlüssel) through cost centres.
---
You could count every drop of glue used for a chair. The time spent measuring it may cost more than the glue.

= 11 | How costs respond to volume | Kostenartenrechnung
- Within a range of activity (Beschäftigungsintervall), fixed costs (Fixkosten) stay constant. Variable costs change with activity. The graphs show constant, stepwise, proportional and progressively flatter (degressiv) paths.
---
One room costs €500 at any output it can handle. If you need a second room, rent jumps to a new level.

= 12 | Loss of value and risks | Kostenartenrechnung
- Depreciation (Abschreibung) records lost value. Straight-line depreciation spreads the amount evenly over useful life. Declining-balance depreciation applies a rate to the remaining replacement value. Outside services (Fremdleistungen) and specific risks (Wagniskosten) also create costs.
---
With no residual value, a €5,000 machine used for five years loses €1,000 per year under the straight-line method.

= 13 | Capital and public charges | Kostenartenrechnung
- Interest (Zinsen) covers borrowed funds and the equity needed for operations. Taxes, fees and levies (Steuern, Gebühren und Abgaben) usually count as product overhead.
---
The owner could invest the money elsewhere. Internal costing can therefore allow for interest even on the owner's own funds.

= 14 | Grouping cost centres | Kostenstellenrechnung
- A cost centre is a part of the firm whose costs are recorded, planned and checked. Preliminary centres (Vorkostenstellen) supply services to final centres (Endkostenstellen). Final centres such as materials, production, administration and sales pass costs to products. Production also distinguishes main, secondary and auxiliary centres (Haupt-, Neben- und Hilfskostenstellen).
---
Maintenance supports assembly. Assembly passes its share of maintenance on to the products.

= 15 | The allocation sheet | Kostenstellenrechnung
- The cost allocation sheet (Betriebsabrechnungsbogen, BAB) distributes product overhead. Assign a cost directly to a centre when possible. Otherwise use a quantity or value key. Auxiliary centres can use the direct, step-down or simultaneous method (Anbau-, Treppen- oder Simultanverfahren). Direct product costs go straight to the object.
---
Rent for the entire building is shared by floor area. A repair bill for one department goes straight to that department.

= 16 | Choosing a costing method | Kostenträgerrechnung
- A cost object (Kostenträger) receives costs. Calculate full cost (Selbstkosten) for production and sale. Use division for one product, equivalence numbers for related products and overhead rates for different products. A quantity base gives a rate per unit. A value base gives a percentage.
---
Identical bottles can share costs equally. Different bottle sizes may need different weights.

= 17 | Division costing | Kostenträgerrechnung
- In division costing (Divisionskalkulation), divide total period cost by the number of units. Each unit has weight one. Its full cost equals the allocation rate (Verrechnungssatz).
---
For 500 identical items costing €2,000 together, divide 2,000 by 500. Each item costs €4.

= 18 | Weighted units | Kostenträgerrechnung
- In equivalence costing (Äquivalenzziffernkalkulation), multiply each quantity by its weight. Divide total cost by the sum of weighted units. Multiply this rate by each product's weight to get its unit cost.
---
200 basic units at weight 1 and 100 deluxe units at weight 2 give 400 weighted units. With €12,000 total cost, each weighted unit costs €30. A deluxe unit costs €60.

= 19 | Overhead rates | Kostenträgerrechnung
- For surcharge costing (Zuschlagskalkulation), divide material overhead by direct materials and production overhead by direct production costs. Add all four amounts for manufacturing cost (Herstellkosten). Divide administration and sales overhead separately by manufacturing cost.
---
Direct materials cost €800 and material overhead costs €120. Divide 120 by 800 to get a 15% rate.

= 20 | From cost to price | Kostenträgerrechnung
- Multiply full cost by one plus the profit rate for the cash price (Barverkaufspreis). Divide by one minus the prompt payment discount (Skonto) for the credit price. Divide by one minus the trade discount (Rabatt) for the net price. Multiply by one plus the VAT rate for the gross price.
---
To keep €98 after a 2% discount, ask for €98 divided by 0.98, or €100. The discount applies to that higher price.

= 21 | Building a bicycle | Unser fiktives Beispiel
- A recycled aluminium frame costs €80, tyres €15 and biodegradable paint €5. Materials (Materialkosten) total €100. Production wages of €30 and machine costs of €10 bring production costs (Fertigungskosten) to €40 per bike.
---
The bike already costs €140 before shared costs and imputed costs are included.

= 22 | Shared costs per bike | Unser fiktives Beispiel
- Rent €5, administration €3 and environmental certification €2 give €10 overhead per bike. A €5,000 machine lasts five years at 1,000 bikes per year. Equity of €10,000 carries 5% imputed interest (kalkulatorische Zinsen).
---
Depreciation is €1,000 per year or €1 per bike. Interest is €500 per year or €0.50 per bike. Together they add €1.50.

= 23 | Total cost per bike | Unser fiktives Beispiel
- The total cost (Gesamtkosten) per bicycle includes €100 materials, €40 production, €10 overhead and €1.50 imputed costs.
---
Add the first two amounts to get €140. Overhead brings that to €150 and the last €1.50 brings it to €151.50. The final sum on the slide includes both depreciation and interest.

= 24 | A company example | Ein Beispiel von…
- Melitta GmbH & Co. KG began in 1908 with the invention of a disposable coffee filter. The slide places its headquarters in Minden and reports about 6,000 staff worldwide and €2.3 billion annual sales (Umsatz). It reports over 1,000 staff and about €285 million sales for Cofresco.
---
Keep the two sets of figures separate. The smaller sales figure describes Cofresco.

= 25 | Sharing overhead in practice | Ein Beispiel von…
- The Cofresco example shows a detailed spreadsheet and an overhead allocation (Umlage der Gemeinkosten) across several cost centres.
---
Read one row across. It shows how one cost is split between departments. Read a column down to see the costs assigned to one department.

= 26 | Costing activities | Prozesskostenrechnung
- Process costing follows activities such as ordering, production and customer service. Cost drivers (Kostentreiber) measure how much activity a product or service causes. Include fixed, variable, direct and indirect costs.
---
If handling an order costs €6, a product that needs five orders uses €30 of order handling.

= 27 | Finding costly steps | Prozesskostenrechnung
- Showing process costs in detail creates transparency (Transparenz). It reveals weak points and ways to cut costs or improve efficiency. Costs can be assigned to departments as well as products.
---
Two products may need equal assembly time but very different amounts of customer support. Separating the steps reveals the difference.

= 28 | Ways to calculate results | Erfolgsrechnungen
- Full costing (Vollkostenbasis) uses the total cost or cost of sales method. Partial costing (Teilkostenbasis) includes single-stage and multi-stage contribution calculations and relative direct cost and contribution accounting.
---
A full-cost view includes all costs. A contribution view lets you see what is left at each stage.

= 29 | Contribution margin | Erfolgsrechnungen auf Teilkostenbasis
- Contribution margin (Deckungsbeitrag) is the amount a cost object provides to cover costs still to be deducted and then generate profit. Subtract variable costs from sales first.
---
If a bike sells for €200 and costs €130 in variable inputs, €70 remains for fixed costs and profit.

= 30 | Adding variable costs | Erfolgsrechnungen auf Teilkostenbasis
- Sales (Umsatz) are €150,000. Variable costs include €40,000 materials, €25,000 production wages, €15,000 sales costs and €10,000 other variable costs.
---
Materials and wages total €65,000. Sales costs and other costs add €25,000. That gives €90,000.

= 31 | Adding fixed costs | Erfolgsrechnungen auf Teilkostenbasis
- Fixed costs (Fixkosten) include salaries of €20,000, rent of €10,000, depreciation of €5,000 and other fixed costs of €5,000.
---
Rent and salaries add to €30,000. The two remaining items add €10,000, making €40,000.

= 32 | From contribution to profit | Erfolgsrechnungen auf Teilkostenbasis
- DB I equals sales less variable costs. DB II also deducts specific fixed costs (spezifische Fixkosten). Here €150,000 less €90,000 gives €60,000 contribution. Deduct €40,000 fixed costs for €20,000 EBIT.
---
The first €40,000 of contribution covers fixed costs. Only the remaining €20,000 is operating profit.

= 33 | Reading the results table | Erfolgsrechnungen auf Teilkostenbasis
- The table (tabellarische Darstellung) starts at €150,000 sales. It groups the four variable items into €90,000 and shows €60,000 contribution. Four fixed items total €40,000. The final result (EBIT) is €20,000.
---
Use each subtotal once. Subtracting both the individual costs and their totals would count each cost twice.

= 34 | Costs that affect a choice | Entscheidungsrechnungen
- Relevant costs (entscheidungsrelevante Kosten) arise because you choose a particular alternative. Future costs common to all alternatives do not distinguish them. Applications include production plans, price limits, break-even and making or buying.
---
If rent is the same in both locations, it cannot decide the choice. A delivery fee charged at only one location can.

= 35 | Choosing the product mix | Programmplanung
- Plan which products to make and how many in the short and long term. Without a bottleneck (Engpass), choose products with positive contribution. With a bottleneck, rank by contribution per unit of scarce capacity.
---
A earns €12 in three machine hours. B earns €10 in two. With machine time scarce, B gives €5 per hour versus €4 for A.

= 36 | Price limits | Preisbestimmung
- A buyer negotiating with suppliers reaches the upper price limit (Preisobergrenze) when the product's contribution falls to zero. The long-term selling price floor (Preisuntergrenze) covers full cost. The short-term floor covers variable cost.
---
With €12 variable cost and €18 full cost, selling at €15 contributes €3 but cannot cover all costs over time.

= 37 | Break-even volume | Break-even-Analyse
- The break-even point (Gewinnschwelle) is where sales revenue covers total cost. Divide fixed costs by selling price minus variable cost per unit.
---
Each unit contributes part of the fixed costs. At equality profit is zero. With positive unit contribution, selling more takes you into profit.

--- exam
Winter 2024/25, second sitting, 4b. Explain break-even analysis and its purpose. Find the threshold with annual fixed costs of €20,000, a price of €300 and variable costs of €150 per unit.
--- solution
#1. Find the sales volume that covers all costs. Use it to judge whether planned sales can avoid a loss.
#2. Each sale contributes €300 − €150 = €150.
#3. Divide €20,000 by €150. The exact threshold is 133⅓ units. Selling 133 loses €50. Selling 134 earns €100, so 134 is the first whole quantity without a loss.
--- exam
Practice exam 2, 3a. EcoBottles sells bottles at €20. Each costs €5 in variable costs. Monthly fixed costs are €15,000 and break-even is 1,000 bottles. Assess three separate changes for break-even and profit. Raise the price to €25, reduce variable cost to €4, or market the brand to sell more bottles.
--- solution
#1. At €25 each bottle contributes €20. Break-even falls to 750. At 1,000 sales profit is €5,000, but the higher price may reduce demand.
#2. With €4 variable cost each bottle contributes €16. Break-even is 937.5, so sell at least 938. At 1,000 sales profit is €1,000 if fixed costs stay unchanged.
#3. More sales alone leave break-even at 1,000. Each extra sale earns €15 before campaign costs. If the campaign adds fixed costs, add them to €15,000 before dividing by €15. Extra contribution must exceed the campaign cost to improve profit.

= 38 | Make or buy | Make-or-buy-Analysen
- Decide how much work to do inside the company (Leistungstiefe). For an existing product compare variable cost and the supplier's price. For extra short-term demand add contribution lost on displaced products. For longer demand use investment appraisal (Investitionsrechnung).
---
Making a part costs €8 but uses time that could earn €4 elsewhere. For that extra order, compare €12 with the supplier's quote.

= 39 | Checking costs | Kontrollrechnungen
- Use planned cost accounting (Plankostenrechnung), variance analysis and project cost checks. The plan is €120,000 for 8,000 units. At 6,000 units actual cost is €110,000 and allowed cost (Sollkosten) is €102,500.
---
Actual cost exceeds allowed cost by €7,500 (Verbrauchsabweichung). The plan allocates €15 per unit, or €90,000 for 6,000 units. The gap from €90,000 to €102,500 is the €12,500 activity variance (Beschäftigungsabweichung).

''');

final bwl5Figures = <String, Figure>{
  '5.8:x0': chain('Follow the electricity cost.', [('What?', 'Electricity'), ('Where?', 'Assembly'), ('For what?', 'Bicycle')]),
  '5.18:x0': grid('The deluxe unit uses twice the resources.', [
    ['1', '€30'], ['2', '€60'],
  ], columns: ['Weight', 'Unit cost'], rows: ['Basic', 'Deluxe']),
  '5.23:x0': bars('Cost per bicycle in euros.', [
    ('Materials', 100, '100'), ('Production', 40, '40'), ('Overhead', 10, '10'), ('Imputed', 1.5, '1.50'),
  ]),
  '5.33:x0': grid('Subtract each group once, in euros.', [
    ['Sales', '150,000'], ['Variable costs', '−90,000'], ['Contribution', '60,000'], ['Fixed costs', '−40,000'], ['EBIT', '20,000'],
  ]),
  '5.35:x0': bars('Contribution per machine hour.', [('A', 4, '€4'), ('B', 5, '€5')]),
  '5.37:e0s0': grid('One extra sale moves the firm into profit.', [
    ['133', '−€50'], ['134', '+€100'],
  ], columns: ['Units sold', 'Profit']),
};

const bwl5Questions = r'''
# 5.4
? Who is an internal reader?
+ An employee
- An outside supplier
- A customer
- A tax officer
! Internal accounting supplies values and quantities to guide operations (Leistungserstellung).

# 5.5
? What does Kosten measure here?
+ Resources used in normal operations
- All bank deposits
- Owner contributions
- All private purchases
! Costs (Kosten) measure resources used in ordinary operations for the period.

# 5.6
? Which figures can full costing use?
+ Actual, normal and planned costs
- Only actual costs
- Only normal costs
- Only planned costs
! Cost accounting (Kostenrechnung) calculates product costs, results and future scenarios.

# 5.7
? Which costs can go straight to a product?
+ Direct costs
- All overhead
- All administration expenses
- All factory rent
! Start with basic costs (Grundkosten) from external accounts and include internal adjustments such as calculated depreciation and interest.

# 5.8
? Which question identifies a cost centre?
+ Where did the cost arise?
- What was bought?
- Which product was it for?
- What was the selling price?
! Cost type (Kostenart) asks what was used.

# 5.9
? Which wage is classed as direct on the slide?
+ Production wages
- Support wages
- Office salaries
- Additional staff costs
! Classify costs as direct or indirect and fixed or variable.

# 5.10
? When is allocation by a key useful?
+ When direct tracing is uneconomical
- When one invoice clearly belongs to one job and is easy to trace
- Only when costs are zero
- Only when prices rise
! Evidence lets you assign a direct cost (Einzelkosten) clearly and economically to one object.

# 5.11
? Which cost stays unchanged within the stated range?
+ Fixed cost
- Proportional variable cost
- Degressive variable cost
- Every material cost
! Within a range of activity (Beschäftigungsintervall), fixed costs (Fixkosten) stay constant.

# 5.12
? What does depreciation represent?
+ Loss of asset value
- A customer payment
- An increase in output
- An owner deposit
! Depreciation (Abschreibung) records lost value.

# 5.13
? Which capital enters the interest calculation?
+ Debt and operating equity
- Debt alone
- Only private savings outside the firm
- Only cash held by customers
! Interest (Zinsen) covers borrowed funds and the equity needed for operations.

# 5.14
? Where do preliminary centres pass their costs?
+ Final cost centres
- Customers directly
- Shareholders
- The tax office
! A cost centre is a part of the firm whose costs are recorded, planned and checked.

# 5.15
? Which is a method for allocating auxiliary centre costs?
+ Treppenverfahren
- Inventory counting
- Break-even analysis
- Straight-line depreciation
! The cost allocation sheet (Betriebsabrechnungsbogen, BAB) distributes product overhead.

# 5.16
? Which method suits related products?
+ Equivalence numbers
- Simple division for identical units
- Break-even analysis
- A cash flow statement
! A cost object (Kostenträger) receives costs.

# 5.17
? What divides the period cost in simple division costing?
+ Number of units
- Interest rate
- Selling price
- Profit
! In division costing (Divisionskalkulation), divide total period cost by the number of units.

# 5.18
? What is the denominator of the allocation rate?
+ Sum of quantities times their weights
- Sum of weights alone
- Only the largest quantity
- Selling price times sales
! In equivalence costing (Äquivalenzziffernkalkulation), multiply each quantity by its weight.

# 5.19
? What is the base for sales overhead on this slide?
+ Manufacturing cost
- Direct materials alone
- Sales revenue
- Net profit
! For surcharge costing (Zuschlagskalkulation), divide material overhead by direct materials and production overhead by direct production costs.

# 5.20
? How do you recover the credit price from the cash price?
+ Divide by one minus the Skonto rate
- Multiply by one minus the Skonto rate
- Subtract VAT
- Divide by the profit rate
! Multiply full cost by one plus the profit rate for the cash price (Barverkaufspreis).

# 5.21
? How much do the three materials cost per bike?
+ €100
- €40
- €140
- €80
! A recycled aluminium frame costs €80, tyres €15 and biodegradable paint €5.

# 5.22
? How much imputed interest falls on one bike?
+ €0.50
- €1
- €1.50
- €5
! Rent €5, administration €3 and environmental certification €2 give €10 overhead per bike.

# 5.23
? What is the final cost per bicycle?
+ €151.50
- €150
- €151
- €140
! The total cost (Gesamtkosten) per bicycle includes €100 materials, €40 production, €10 overhead and €1.50 imputed costs.

# 5.24
? Which annual sales figure does the slide give for Cofresco?
+ About €285 million
- About €2.3 billion
- About €6 million
- About €1 billion
! Melitta GmbH & Co.

# 5.25
? What does the example allocate across cost centres?
+ Overhead
- Customer discounts
- Dividend payments
- Loan principal
! Read one row across.

# 5.26
? What measures the activity that causes costs?
+ A cost driver
- An owner's deposit
- A selling price
- A tax rate
! Process costing follows activities such as ordering, production and customer service.

# 5.27
? What can detailed process costs reveal?
+ Where a process can improve
- The legal form required by law
- Future exchange rates
- The exact market price
! Showing process costs in detail creates transparency (Transparenz).

# 5.28
? Which belongs to partial costing?
+ Multi-stage contribution calculation
- Total cost method
- Cost of sales method
- Balance sheet comparison
! Full costing (Vollkostenbasis) uses the total cost or cost of sales method.

# 5.29
? What does contribution margin help cover first after variable costs?
+ Fixed costs
- Variable costs a second time
- Customer loans
- Owner withdrawals
! Contribution margin (Deckungsbeitrag) is the amount a cost object provides to cover costs still to be deducted and then generate profit.

# 5.30
? What is the variable cost total?
+ €90,000
- €150,000
- €65,000
- €40,000
! Sales (Umsatz) are €150,000.

# 5.31
? How much is fixed rent in this example?
+ €10,000
- €20,000
- €5,000
- €40,000
! Fixed costs (Fixkosten) include salaries of €20,000, rent of €10,000, depreciation of €5,000 and other fixed costs of €5,000.

# 5.32
? What is DB I in the example?
+ €60,000
- €20,000
- €40,000
- €90,000
! DB I equals sales less variable costs.

# 5.33
? What is the last result in the table?
+ €20,000 EBIT
- €60,000 EBIT
- €90,000 EBIT
- €40,000 EBIT
! The table (tabellarische Darstellung) starts at €150,000 sales.

# 5.34
? Which cost matters when comparing alternatives?
+ A cost caused only by one option
- A future cost identical for all options
- Rent unchanged in every option
- The same insurance premium in all cases
! Relevant costs (entscheidungsrelevante Kosten) arise because you choose a particular alternative.

# 5.35
? With a bottleneck, what should you compare?
+ Contribution per unit of scarce capacity
- Sales price alone
- Total staff alone
- Fixed rent per month
! Plan which products to make and how many in the short and long term.

# 5.36
? What sets the long-term selling price floor?
+ Full cost
- Variable cost alone
- Fixed cost alone
- Zero contribution in supplier negotiations
! A buyer negotiating with suppliers reaches the upper price limit (Preisobergrenze) when the product's contribution falls to zero.

# 5.37
? What divides fixed cost in the break-even formula?
+ Price minus variable unit cost
- Price plus variable unit cost
- Total revenue
- Fixed cost per unit
! The break-even point (Gewinnschwelle) is where sales revenue covers total cost.

# 5.38
? What must you add when extra work displaces another product?
+ Lost contribution
- The full sales of every product
- All past investment
- The supplier's profit
! Decide how much work to do inside the company (Leistungstiefe).

# 5.39
? What is the consumption variance in the diagram?
+ €7,500
- €12,500
- €20,000
- €10,000
! Use planned cost accounting (Plankostenrechnung), variance analysis and project cost checks.
''';

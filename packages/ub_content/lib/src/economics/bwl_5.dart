import '../figure.dart';
import '../figure_kinds.dart';
import '../script.dart';

final bwl5 = lecture(5, 'Internal accounting', r'''
= 4 | Internal accounting | Interne Unternehmensrechnung
- Internal accounting determines and provides information on values and quantities (wert- und mengenmäßige Größen). This information is needed to steer the creation of goods and services in the company (betriebliche Leistungserstellung).
- Recipients of the information (Informationsadressaten): supervisory bodies (Aufsichtsgremien), members of the executive board or management (Vorstand, Geschäftsführung), members of the management team (Management), employees (Arbeitnehmer).
---
A shift leader needs both the number of bicycles built and what they cost.

= 5 | Costs and output | Kosten und Leistung
- Costs (Kosten) are equivalents of expenses (Aufwandsäquivalente), set for certain calculation purposes (kalkulatorische Zwecke). They result above all from using up or using goods in the normal activity of companies. Normal means usual, related to the purpose of the business and to the period (gewöhnlich, betriebszweck- und periodenbezogen).
- Output (Leistungen) means equivalents of income (Ertragsäquivalente), set for certain calculation purposes. They result above all from making, selling or providing goods in the normal activity of companies.
---
Wood used this month counts as a cost. The tables made from it count as output even if they are still in stock.

= 6 | Cost accounting and operating statistics | Kurze Abgrenzung
- Cost accounting (Kostenrechnung) and operating statistics (Betriebsstatistik) belong to internal accounting.
- Cost accounting covers:
- Calculations by cost object (Kalkulationen mittels Kostenträger).
- Profit calculations and future scenarios (Erfolgsrechnungen und Zukunftsszenarien).
- Decision and control calculations by cost centre (Entscheidungs- und Kontrollrechnungen mittels Kostenstellen).
- Partial costing (Teilkostenrechnung) based on actual, normal and planned costs (Ist-, Normal- und Plankosten).
- Full costing (Vollkostenrechnung) based on actual, normal and planned costs.
- Operating statistics are for management and serve all departments as a basis.
---
A workshop can compare the hours it planned with the hours recorded for each job.

= 7 | Cost accounting: the procedure | Kostenrechnung - Vorgehen
- External accounting and additional costs (externes Rechnungswesen und Zusatzkosten): basic costs (Grundkosten), additional costs, imputed depreciation and interest (kalkulatorische Abschreibungen und Zinsen).
- Determining the costs: cost type accounting (Kostenartenrechnung). Which type of cost has arisen or will arise in future?
- Overheads of cost objects (Kostenträgergemeinkosten): distribution to cost centres (cost allocation sheet, Betriebsabrechnungsbogen), to final cost centres (Endkostenstellen) and to cost objects (calculation rates, Kalkulationssätze).
- Direct costs of cost objects (Kostenträgereinzelkosten): direct assignment is possible.
- Result: costs of the cost object for profit, decision and control calculations.
---
Trace a bicycle frame straight to a bike. Share the cost of the assembly hall among the bikes that use it.

= 8 | Cost and output accounting in a nutshell | Kosten- und Leistungsrechnung in a nutshell
- Cost type accounting (Kostenartenrechnung): which costs have arisen?
- Direct costs (Einzelkosten) can be assigned directly. They go straight to cost object accounting.
- Overheads (Gemeinkosten) can be assigned indirectly. They first go to cost centre accounting.
- Cost centre accounting (Kostenstellenrechnung): where have the costs arisen?
- Cost object accounting (Kostenträgerrechnung): what have the costs arisen for? → Output (Leistungen).
---
Electricity is the type, assembly is the centre and a bike is the object.

= 9 | Cost types: materials and staff | Kostenartenrechnung
- Cost type accounting ends in identifying direct costs and overheads, as well as fixed and variable costs.
- Material costs (Materialkosten): raw materials (Rohstoffe) and goods (Waren) = direct costs. Auxiliary and operating materials (Hilfs- und Betriebsstoffe) = overheads.
- They are valued at purchase or replacement value (Anschaffungs- oder Wiederbeschaffungswert).
- The quantity used is found by the inventory method, the continuous recording method or the retrograde method (Inventur-, Fortschreibungs- oder retrograde Methode).
- Staff costs (Personalkosten): production wages (Fertigungslöhne) = direct costs, auxiliary wages (Hilfslöhne) = overheads.
- Salaries (Gehälter) = overheads. Additional staff costs (Personalzusatzkosten) = overheads.
- Imputed owner's salary (kalkulatorischer Unternehmerlohn).
---
A worker logs time on a specific order. A supervisor helps many orders, so the firm shares the supervisor's salary.

= 10 | Direct costs and overheads | Kostenartenrechnung
- Direct costs (Einzelkosten): documents (Belege) allow them to be assigned clearly to a cost object (Kostenobjekt) in an economical way. Direct assignment.
- Overheads (Gemeinkosten): they cannot be assigned clearly to a cost object by documents, or not in an economical way.
- Overheads are assigned by keys (Schlüssel) in cost centre accounting, through direct costs of cost centres and overheads of cost centres (Kostenstelleneinzelkosten, Kostenstellengemeinkosten).
---
You could count every drop of glue used for a chair. The time spent measuring it may cost more than the glue.

= 11 | Fixed and variable costs | Kostenartenrechnung
- Fixed costs (fixe Kosten) do not change within a certain range of activity (Beschäftigungsintervall) when activity changes.
- Variable costs (variable Kosten) change within a certain range of activity when activity changes.
- The four charts show costs K over activity x (Beschäftigung):

| Course (Verlauf) | What the line does |
| Fixed (fix) | Stays level |
| Step-fixed (intervall-/sprungfix) | Rises in steps |
| Proportional (proportional) | Rises as a straight line |
| Degressive (degressiv) | Rises, but gets flatter |

---
One room costs €500 at any output it can handle. If you need a second room, rent jumps to a new level.

= 12 | Depreciation, outside services and risks | Kostenartenrechnung
- Depreciation (Abschreibungen): shows decreases in the value of assets. Imputed depreciation (kalkulatorische Abschreibungen) is used in cost accounting.
- Straight-line depreciation (lineare Abschreibung), AfA:

$$! \text{AfA} = \frac{\text{replacement cost}}{\text{useful life}} $$

- Declining-balance depreciation (degressive Abschreibung):

$$! \text{AfA} = \text{remaining replacement cost}\times\text{depreciation rate} $$

- German terms: replacement cost (Wiederbeschaffungskosten), useful life (Nutzungsdauer), depreciation rate (Abschreibungssatz).
- Costs of outside services (Fremdleistungskosten): use of services from external providers.
- Risk costs (Wagniskosten): individual risks (Einzelrisiken) are taken into account.
---
With no residual value, a €5,000 machine used for five years loses €1,000 per year under the straight-line method.

= 13 | Interest and public charges | Kostenartenrechnung
- Interest (Zinsen): interest on debt capital (Fremdkapitalzinsen) and interest on the equity contained in the capital needed for operations (betriebsnotwendiges Kapital).
- Taxes, fees and levies (Steuern, Gebühren und Abgaben): usually overheads of cost objects (Kostenträgergemeinkosten).
---
The owner could invest the money elsewhere. Internal costing can therefore allow for interest even on the owner's own funds.

= 14 | Cost centres | Kostenstellenrechnung
- Cost centres (Kostenstellen) are parts of a company whose costs are recorded, planned and checked.
- Division by calculation (rechentechnische Gesichtspunkte):
- Preliminary cost centres (Vorkostenstellen) = costs of internal services, which are charged completely to final cost centres.
- Final cost centres (Endkostenstellen) = costs are charged completely to cost objects: materials (management), production, administration and sales.
- Division by production (produktionstechnische Gesichtspunkte): main cost centres (Hauptkostenstellen), secondary cost centres (Nebenkostenstellen), auxiliary cost centres (Hilfskostenstellen = Vorkostenstellen).
---
Maintenance supports assembly. Assembly passes its share of maintenance on to the products.

= 15 | The cost allocation sheet | Kostenstellenrechnung
- This leads to the cost allocation sheet (Betriebsabrechnungsbogen, BAB).
- Direct costs of cost objects (Kostenträgereinzelkosten) are assigned directly.
- Overheads of cost objects (Kostenträgergemeinkosten) are divided:
- Direct costs of cost centres (Kostenstelleneinzelkosten) → can be assigned directly to cost centres.
- Overheads of cost centres (Kostenstellengemeinkosten) → assigned to cost centres by keys: quantity key or value key (Mengenschlüssel oder Wertschlüssel).
- For auxiliary cost centres → direct method, step-down method and simultaneous method (Anbauverfahren, Treppenverfahren und Simultanverfahren).
---
Rent for the entire building is shared by floor area. A repair bill for one department goes straight to that department.

= 16 | Cost objects and calculation | Kostenträgerrechnung
- Cost objects (Kostenträger) are the objects to which certain costs of companies are distributed.
- Calculation (Kalkulation): finding the full cost (Selbstkosten) that arises in the production and sale of the cost objects.
- Division costing (Divisionskalkulation) → one product.
- Equivalence number costing (Äquivalenzziffernrechnung) → related products.
- Overhead costing (Zuschlagskalkulation) → different products.
- The costs to be charged are related to a reference base (Bezugsbasis): with a quantity it is a charging rate (Verrechnung), with a value a surcharge (Zuschlag).
---
Identical bottles can share costs equally. Different bottle sizes may need different weights.

= 17 | Division costing | Kostenträgerrechnung
Division costing (Divisionskalkulation):

$$! Vs = \frac{K}{\sum_{i=1}^{n} (X_i \times 1)} $$
$$! Sk = Vs\times 1 $$

| Symbol | Meaning |
| Vs | Charging rate (Verrechnungssatz), € per unit |
| K | Total costs of the period (Gesamtkosten der Periode), € |
| n | Number of cost objects (Anzahl der Kostenträger) |
| $X_i$ | Units of cost object i produced or sold in the period |
| Sk | Full cost per unit (Selbstkosten je Stück), € per unit |

---
For 500 identical items costing €2,000 together, divide 2,000 by 500. Each item costs €4.

= 18 | Equivalence number costing | Kostenträgerrechnung
Equivalence number costing (Äquivalenzziffernkalkulation):

$$! Vs = \frac{K}{\sum_{i=1}^{n} (X_i \times Az_i)} $$
$$! Sk_i = Vs\times Az_i $$

| Symbol | Meaning |
| Vs | Charging rate (Verrechnungssatz), € per unit |
| K | Total costs of the period (Gesamtkosten der Periode), € |
| n | Number of cost objects (Anzahl der Kostenträger) |
| $X_i$ | Units of cost object i produced and sold in the period |
| $Az_i$ | Equivalence number of cost object i (Äquivalenzziffer, Äz) |
| $Sk_i$ | Full cost per cost object i (Selbstkosten), € per unit |

---
200 basic units at weight 1 and 100 deluxe units at weight 2 give 400 weighted units. With €12,000 total cost, each weighted unit costs €30. A deluxe unit costs €60.

= 19 | Overhead costing: surcharge rates | Kostenträgerrechnung
Overhead costing (Zuschlagskalkulation), finding the company's surcharge rates (Zuschlagssätze):

$$! Zs_{MGK} = \frac{MGK}{\sum_{i=1}^{n} (X_i \times MEk_i)} = \frac{MGK}{MEK} $$
$$! Zs_{FGK} = \frac{FGK}{\sum_{i=1}^{n} (X_i \times FEk_i)} = \frac{FGK}{FEK} $$
$$! HK = MGK + MEK + FGK + FEK $$
$$! Zs_{VwGK} = \frac{VwGK}{HK} $$
$$! Zs_{VtGK} = \frac{VtGK}{HK} $$

- MGK, MEK: material overheads and direct material costs (Materialgemeinkosten, Materialeinzelkosten). FGK, FEK: production overheads and direct production costs (Fertigungsgemeinkosten, Fertigungseinzelkosten).
- HK: manufacturing costs (Herstellkosten). VwGK, VtGK: administration and sales overheads (Verwaltungs- und Vertriebsgemeinkosten).
---
Direct materials cost €800 and material overhead costs €120. Divide 120 by 800 to get a 15% rate.

= 20 | Overhead costing: selling prices | Kostenträgerrechnung
Overhead costing (Zuschlagskalkulation), finding the selling prices (Verkaufspreise) of cost object i:

$$! \text{cash price} = \text{full cost}\times (1 + \text{profit rate}) $$
$$! \text{target price} = \frac{\text{cash price}}{1 - \text{cash discount rate}} $$
$$! \text{net price} = \frac{\text{target price}}{1 - \text{rebate rate}} $$
$$! \text{gross price} = \text{net price}\times (1 + \text{VAT rate}) $$

- German terms: Barverkaufspreis, Selbstkosten, Gewinnaufschlagssatz; Zielverkaufspreis, Skontosatz; Nettoverkaufspreis, Rabattsatz; Bruttoverkaufspreis, Umsatzsteuersatz.
---
To keep €98 after a 2% discount, ask for €98 divided by 0.98, or €100. The discount applies to that higher price.

= 21 | Our fictional example: materials and production | Unser fiktives Beispiel
| Item | Per bicycle |
| Recycled aluminium frame (recycelter Aluminiumrahmen) | €80.00 |
| Environmentally friendly tyres (umweltfreundliche Reifen) | €15.00 |
| Biodegradable paint (biologisch abbaubare Lackierung) | €5.00 |
| Total material costs (Materialkosten, sustainable raw materials) | 80 + 15 + 5 = €100.00 |
| Wages of the production workers (Löhne) | €30.00 |
| Machine costs (Maschinenkosten: depreciation, electricity) | €10.00 |
| Total production costs (Fertigungskosten) | 30 + 10 = €40.00 |

---
The bike already costs €140 before shared costs and imputed costs are included.

= 22 | Our fictional example: overheads and imputed costs | Unser fiktives Beispiel
| Item | Per bicycle |
| Rent of the production site (Miete der Produktionsstätte) | €5.00 |
| Administration costs (Verwaltungskosten) | €3.00 |
| Additional costs for environmental certification (Umweltzertifizierungen) | €2.00 |
| Total overheads (Gemeinkosten, sustainable practices) | 5 + 3 + 2 = €10.00 |
| Imputed depreciation (kalkulatorische Abschreibungen) | €1.00 |
| Imputed interest (kalkulatorische Zinsen) | €0.50 |
| Total imputed costs (kalkulatorische Kosten) | 1.00 + 0.50 = €1.50 |

- Depreciation, assumed: machine value €5,000, useful life 5 years, production of 1,000 bicycles per year = €1.00 per bicycle.
- Interest, assumed: equity of €10,000 at an interest rate of 5%, production of 1,000 bicycles per year = €0.50 per bicycle.
---
Depreciation is €1,000 per year or €1 per bike. Interest is €500 per year or €0.50 per bike. Together they add €1.50.

= 23 | Our fictional example: total costs | Unser fiktives Beispiel
| Item | Per bicycle |
| Material costs (Materialkosten) | €100.00 |
| Production costs (Fertigungskosten) | €40.00 |
| Overheads (Gemeinkosten) | €10.00 |
| Imputed costs (kalkulatorische Kosten) | €1.50 |
| Total costs (Gesamtkosten) | 100 + 40 + 10 + 1.50 = €151.50 |

- What now? → Next time, more on the allocation of overheads (Zuteilung von Gemeinkosten).
---
Add the first two amounts to get €140. Overhead brings that to €150 and the last €1.50 brings it to €151.50. The final sum on the slide includes both depreciation and interest.

= 24 | An example from Melitta | Ein Beispiel von…
- Melitta GmbH & Co. KG.
- Founded in 1908 by Amalie Auguste Melitta Bentz, inventor of the disposable coffee filter (Einweg-Kaffeefilter).
- Based in Minden.
- About 6,000 employees worldwide.
- About €2.3 billion in sales (Umsatz) per year.
- Cofresco → more than 1,000 employees and about €285 million in sales per year.
---
Keep the two sets of figures separate. The smaller sales figure describes Cofresco.

= 25 | An example from Cofresco | Ein Beispiel von…
- The slide shows two screens from Cofresco: a large cost table and a sheet for allocating overheads to cost centres (Umlage der Gemeinkosten auf Kostenstellen).
- The sheet lists each type of overhead with its distribution key (Verteilungsschlüssel), its amount, and the share for each cost centre.
---
Read one row across. It shows how one cost is split between departments. Read a column down to see the costs assigned to one department.

= 26 | Process costing: features | Prozesskostenrechnung
- Process orientation (Prozessorientierung): the focus is on the individual processes in a company, such as ordering, production or customer service. This makes the efficiency and economy (Effizienz und Wirtschaftlichkeit) of these processes easier to follow.
- Cost object accounting (Kostenträgerrechnung): costs are assigned to the cost objects (products or services) through the relevant processes. This is often done with cost drivers (Kostentreiber), which quantify what causes the costs.
- Cost elements (Kostenelemente): process costing separates variable and fixed costs. It records both direct and indirect costs caused by the processes.
---
If handling an order costs €6, a product that needs five orders uses €30 of order handling.

= 27 | Process costing: benefits | Prozesskostenrechnung
- Transparency (Transparenz): showing cost structures in detail makes weak points and potential for improvement in the processes visible. Companies can take targeted measures to cut costs and raise efficiency.
- Use of cost centres (Einsatz von Kostenstellen): costs are assigned not only to products but also to different cost centres. This allows a differentiated analysis.
---
Two products may need equal assembly time but very different amounts of customer support. Separating the steps reveals the difference.

= 28 | Profit calculations | Erfolgsrechnungen
Full cost basis (Vollkostenbasis):
- Total cost method (Gesamtkostenverfahren).
- Cost of sales method (Umsatzkostenverfahren).

Partial cost basis (Teilkostenbasis):
- Single-stage contribution accounting (einstufige Deckungsbeitragsrechnung).
- Multi-stage contribution accounting (mehrstufige Deckungsbeitragsrechnung).
- Relative direct cost and contribution accounting (relative Einzelkosten- und Deckungsbeitragsrechnung).
---
A full-cost view includes all costs. A contribution view lets you see what is left at each stage.

= 29 | Contribution margin | Erfolgsrechnungen auf Teilkostenbasis
- The contribution margin (Deckungsbeitrag) is the amount that a cost object contributes to covering costs not yet subtracted, and so to profit (Erfolg).
- The chart splits sales revenue in two steps:

| Sales revenue (Umsatzerlös) | Then |
| Variable costs (variable Selbstkosten) | Variable costs (variable Selbstkosten) |
| Contribution margin (Deckungsbeitrag) | Fixed costs (fixe Kosten) + profit (Erfolg) |

---
If a bike sells for €200 and costs €130 in variable inputs, €70 remains for fixed costs and profit.

= 30 | Contribution example: variable costs | Erfolgsrechnungen auf Teilkostenbasis
Example of contribution accounting (Deckungsbeitragsrechnung):

| Item | Amount |
| Sales (Umsatz) | €150,000 |
| Material costs (Materialkosten) | €40,000 |
| Production wages (Fertigungslöhne) | €25,000 |
| Sales costs (Vertriebskosten) | €15,000 |
| Other variable costs (sonstige variable Kosten) | €10,000 |
| Total variable costs (variable Kosten) | €90,000 |

---
Materials and wages total €65,000. Sales costs and other costs add €25,000. That gives €90,000.

= 31 | Contribution example: fixed costs | Erfolgsrechnungen auf Teilkostenbasis
Example of contribution accounting (Deckungsbeitragsrechnung):

| Fixed costs (fixe Kosten) | Amount |
| Salaries (Gehälter) | €20,000 |
| Rent (Miete) | €10,000 |
| Depreciation (Abschreibungen) | €5,000 |
| Other fixed costs (sonstige Fixkosten) | €5,000 |
| Total (Summe) | €40,000 |

---
Rent and salaries add to €30,000. The two remaining items add €10,000, making €40,000.

= 32 | From contribution margin to profit | Erfolgsrechnungen auf Teilkostenbasis
$$! \text{DB I} = \text{sales} - \text{variable costs} $$
$$! \text{DB II} = \text{sales} - \text{variable costs} - \text{specific fixed costs} $$

- DB = contribution margin (Deckungsbeitrag). Specific fixed costs = spezifische Fixkosten.
- In our case: DB I = €150,000 − €90,000 = €60,000.
- Result (Ergebnis, EBIT) = €60,000 − €40,000 = €20,000.
- Variable costs are subtracted from sales. This shows how DB I is used to cover fixed costs and to earn a profit.
---
The first €40,000 of contribution covers fixed costs. Only the remaining €20,000 is operating profit.

= 33 | The calculation as a table | Erfolgsrechnungen auf Teilkostenbasis
Presentation as a table (tabellarische Darstellung), summary of the profit calculation:

| Item (Position) | Amount in € |
| Sales (Umsatz) | 150,000 |
| − Material costs | 40,000 |
| − Production wages | 25,000 |
| − Sales costs | 15,000 |
| − Other variable costs | 10,000 |
| = Total variable costs | 90,000 |
| = Contribution margin (Deckungsbeitrag) | 60,000 |
| − Salaries | 20,000 |
| − Rent | 10,000 |
| − Depreciation | 5,000 |
| − Other fixed costs | 5,000 |
| = Total fixed costs | 40,000 |
| = Result (EBIT) | 20,000 |

---
Use each subtotal once. Subtracting both the individual costs and their totals would count each cost twice.

= 34 | Decision calculations | Entscheidungsrechnungen
- Costs relevant to a decision (entscheidungsrelevante Kosten) are costs expected to be caused only by one particular alternative. Future costs that several alternatives have in common are not specific to one alternative, so they are not relevant costs.
- Programme planning (Programmplanung) for production.
- Price setting (Preisbestimmung): lower and upper price limits.
- Break-even analysis for profit thresholds (Gewinnschwellen).
- Make-or-buy analyses with regard to the depth of production (Leistungstiefe).
---
If rent is the same in both locations, it cannot decide the choice. A delivery fee charged at only one location can.

= 35 | Programme planning | Programmplanung
- It decides which products are made in which quantity, in the short and the long term.
- Without a bottleneck (Engpass): cost objects with a positive contribution margin (positiver Deckungsbeitrag).
- With a bottleneck: the output with the largest contribution margin in relation to the use of the bottleneck factor (Engpassfaktor).
- Contribution margin in relation to the load on the bottleneck in units (Engpassbelastung in Stück).
---
A earns €12 in three machine hours. B earns €10 in two. With machine time scarce, B gives €5 per hour versus €4 for A.

= 36 | Price setting | Preisbestimmung
Upper price limits (Preisobergrenzen):
- For negotiations with suppliers in procurement (Beschaffungsbereich).
- The limit is reached when products only just stop earning a contribution margin (keinen Deckungsbeitrag mehr).

Lower price limits (Preisuntergrenzen):
- Long-term lower price limit: full cost (Selbstkosten).
- Short-term lower price limit: variable costs (variable Selbstkosten).
---
With €12 variable cost and €18 full cost, selling at €15 contributes €3 but cannot cover all costs over time.

= 37 | Break-even analysis | Break-even-Analyse
- Also called Gewinnschwellenanalyse.
- It finds the sales and production quantity from which costs are covered by sales revenue, so that a profit is made.
- Break-even point (Kostendeckungspunkt, Gewinnschwelle):

$$! x_{Be} = \frac{K_f}{p - k_v} $$

- $K_f$: fixed costs. $p$: price. $k_v$: variable costs per unit.
- The chart shows sales revenue (Umsatzerlös) and total costs (Gesamtkosten) over activity x. The lines cross at the break-even point. Before it there is a loss (Verlust), after it a profit (Gewinn).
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

= 38 | Make-or-buy analyses | Make-or-buy-Analysen
- Optimising the depth of production (Leistungstiefe) by buying in (Buy) goods and services.
- Buying in goods made in-house so far: variable costs (variable Selbstkosten) versus offer price (Angebotspreis).
- Buying in goods with additional demand:
- Short-term increase in demand: variable costs plus contribution margins of products that cannot be produced, versus offer price.
- Longer-lasting increases in demand: investment calculation (Investitionsrechnung).
---
Making a part costs €8 but uses time that could earn €4 elsewhere. For that extra order, compare €12 with the supplier's quote.

= 39 | Control calculations | Kontrollrechnungen
Planned cost accounting (Plankostenrechnungen), read from the chart:

| Figure | Costs | Activity x |
| Planned costs (Plankosten) | €120,000 | 8,000 units |
| Actual costs (Istkosten) | €110,000 | 6,000 units |
| Target costs (Sollkosten) | €102,500 | 6,000 units |

- Consumption variance (Verbrauchsabweichung) ΔV = €7,500.
- Activity variance (Beschäftigungsabweichung) ΔB = €12,500.
- The lines show target costs (Sollkosten) and charged planned costs (verrechnete Plankosten).
- Also: analyses of result variances (Ergebnisabweichungsanalysen) and cost controls of projects (Kostenkontrollen von Projekten).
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
? Who is a recipient of internal accounting?
+ An employee
- An outside supplier
- A customer
- A tax officer
! The slide lists supervisory bodies, the board, management and employees.

# 5.4
? What is the information from internal accounting needed for?
+ Steering the creation of goods and services
- Informing the tax authorities
- Setting the legal form
- Trading on the stock exchange
! It is needed to steer the betriebliche Leistungserstellung.

# 5.5
? What are costs (Kosten), according to the definition?
+ Equivalents of expenses
- Equivalents of income
- Bank deposits
- Contributions of the owner
! Costs are Aufwandsäquivalente for certain calculation purposes.

# 5.5
? From what does output (Leistung) result above all?
+ Making, selling or providing goods
- Using up goods
- Paying taxes
- Borrowing money
! Leistungen are Ertragsäquivalente from Herstellung, Verkauf or Bereitstellung of goods.

# 5.5
? What does “normal activity” mean in both definitions?
+ Usual and related to the business purpose and period
- Without any costs
- Checked by the state
- The same in every company
! The slide explains normal as gewöhnlich, betriebszweck- und periodenbezogen.

# 5.6
? On which costs can full costing be based?
+ Actual, normal and planned costs
- Only actual costs
- Only normal costs
- Only planned costs
! Partial and full costing both use Ist-, Normal- und Plankosten.

# 5.6
? What serves management and all departments as a basis?
+ Operating statistics
- The notes
- Delivery notes
- The commercial register
! The slide says this about Betriebsstatistik.

# 5.7
? Which costs can be assigned directly to the cost object?
+ Kostenträgereinzelkosten
- Kostenträgergemeinkosten
- Costs of preliminary cost centres
- All additional costs
! For direct costs, the slide says direct assignment is possible.

# 5.7
? What is used to distribute overheads to the cost centres?
+ The cost allocation sheet
- The balance sheet
- The notes
- The delivery note
! The Betriebsabrechnungsbogen distributes overheads to cost centres.

# 5.8
? Which question does cost centre accounting ask?
+ Where have the costs arisen?
- Which costs have arisen?
- What have the costs arisen for?
- When must the costs be paid?
! Kostenstellenrechnung: Wo sind die Kosten entstanden?

# 5.8
? Which costs go through cost centre accounting?
+ Overheads
- Direct costs
- Both kinds
- Neither kind
! Only Gemeinkosten take the step through cost centres.

# 5.8
? Which question belongs to cost object accounting?
+ What have the costs arisen for?
- Which costs have arisen?
- Where have the costs arisen?
- Who has paid the costs?
! Kostenträgerrechnung: Wofür sind die Kosten entstanden?

# 5.9
? Which staff costs are direct costs?
+ Production wages
- Auxiliary wages
- Salaries
- Additional staff costs
! Fertigungslöhne are Einzelkosten. The rest are Gemeinkosten.

# 5.9
? Which materials count as overheads?
+ Auxiliary and operating materials
- Raw materials
- Goods
- Raw materials and goods
! Hilfs- und Betriebsstoffe = Gemeinkosten.

# 5.9
? Which method can find the quantity of material used?
+ Retrograde method
- Step-down method
- Simultaneous method
- Division costing
! The slide names the inventory, continuous recording and retrograde methods.

# 5.10
? What makes a cost a direct cost?
+ Clear and economical assignment by documents
- It never changes
- It is paid in cash
- It arises in administration
! Einzelkosten can be assigned clearly by Belege in an economical way.

# 5.10
? How are overheads assigned?
+ By keys in cost centre accounting
- By documents for each product
- By the tax office
- They are not assigned
! The slide names Zurechnung über Schlüssel in der Kostenstellenrechnung.

# 5.11
? Which costs do not change within the range of activity?
+ Fixed costs
- Variable costs
- Proportional costs
- Degressive costs
! Fixe Kosten stay the same within a certain Beschäftigungsintervall.

# 5.11
? How does the degressive cost curve run?
+ It rises but gets flatter
- It rises in steps
- It stays level
- It falls to zero
! The chart “Degressiver Verlauf” gets flatter as activity rises.

# 5.11
? Which cost course rises in steps?
+ Step-fixed
- Proportional
- Degressive
- Fixed
! The chart “Intervall-/Sprungfixer Verlauf” shows steps.

# 5.12
? What does depreciation show?
+ Decreases in the value of assets
- Payments from customers
- Growth of output
- Contributions of the owner
! Abschreibungen show Wertminderungen des Vermögens.

# 5.12
? Which method multiplies the remaining replacement cost by a rate?
+ Declining-balance depreciation
- Straight-line depreciation
- Division costing
- Process costing
! Degressive: AfA = remaining replacement cost × depreciation rate.

# 5.12
? What do risk costs (Wagniskosten) take into account?
+ Individual risks
- Taxes
- Wages
- External services
! The slide says Berücksichtigung von Einzelrisiken.

# 5.13
? On which capital is interest calculated as a cost?
+ Debt capital and the equity needed for operations
- Debt capital only
- Equity only
- Private savings only
! The slide includes Fremdkapitalzinsen and interest on equity in the betriebsnotwendiges Kapital.

# 5.13
? How are taxes, fees and levies usually classified?
+ As overheads of cost objects
- As direct costs
- As profit
- As output
! In der Regel Kostenträgergemeinkosten.

# 5.14
? Where are the costs of preliminary cost centres charged?
+ To final cost centres
- To customers
- To shareholders
- To the tax office
! Vorkostenstellen are charged completely to Endkostenstellen.

# 5.14
? Which area is a final cost centre?
+ Sales
- Customers
- Suppliers
- Tax authorities
! Final cost centres are materials, production, administration and sales.

# 5.14
? Which cost centres are the same as Vorkostenstellen?
+ Auxiliary cost centres
- Main cost centres
- Secondary cost centres
- Final cost centres
! The slide writes Hilfskostenstellen (=Vorkostenstellen).

# 5.15
? Which method is used for auxiliary cost centres?
+ Treppenverfahren
- Inventory method
- Break-even analysis
- Straight-line depreciation
! The slide lists Anbau-, Treppen- und Simultanverfahren.

# 5.15
? How are overheads of cost centres assigned to cost centres?
+ By quantity or value keys
- By documents only
- By equal shares
- By the sales price
! The slide names Mengenschlüssel oder Wertschlüssel.

# 5.16
? Which method suits related products?
+ Equivalence number costing
- Division costing
- Overhead costing
- Break-even analysis
! Äquivalenzziffernrechnung → verwandte Produkte.

# 5.16
? Which method suits a single product?
+ Division costing
- Equivalence number costing
- Overhead costing
- Contribution accounting
! Divisionskalkulation → ein Produkt.

# 5.16
? What is used when the reference base is a value?
+ A surcharge (Zuschlag)
- A charging rate (Verrechnung)
- A discount
- A tax rate
! Quantity means Verrechnung, value means Zuschlag.

# 5.17
? What does K stand for in the division costing formula?
+ Total costs of the period
- Number of cost objects
- Full cost per unit
- Charging rate
! K = Gesamtkosten der Periode, in euros.

# 5.17
? How is the full cost per unit Sk found in division costing?
+ Vs × 1
- K × n
- Vs + K
- n / K
! The formula is Sk = Vs × 1.

# 5.18
? By what is each quantity multiplied in the denominator?
+ Its equivalence number
- Its price
- The total costs
- The profit rate
! The denominator adds up quantity × equivalence number for all cost objects.

# 5.18
? How is the full cost of cost object i found with equivalence numbers?
+ Charging rate × its equivalence number
- Total costs × its quantity
- Quantity / equivalence number
- Charging rate + equivalence number
! The formula is Sk = Vs × Äz.

# 5.19
? What is the base of the surcharge rate for sales overheads?
+ Manufacturing costs HK
- Direct material costs MEK
- Sales revenue
- Direct production costs FEK
! The rate is VtGK / HK.

# 5.19
? What makes up the manufacturing costs HK?
+ MGK + MEK + FGK + FEK
- VwGK + VtGK
- MEK + FEK only
- MGK + FGK only
! HK adds the overheads and direct costs of materials and production.

# 5.19
? How is the surcharge rate for material overheads found?
+ MGK / MEK
- MEK / MGK
- MGK / HK
- FGK / FEK
! Material overheads are divided by direct material costs.

# 5.20
? How is the target price (Zielverkaufspreis) found?
+ Cash price / (1 − cash discount rate)
- Cash price × (1 + VAT rate)
- Net price / (1 − rebate rate)
- Full cost × (1 + profit rate)
! The cash price is divided by one minus the Skontosatz.

# 5.20
? Which step gives the gross price (Bruttoverkaufspreis)?
+ Net price × (1 + VAT rate)
- Net price − VAT rate
- Target price / (1 − rebate rate)
- Full cost × (1 + profit rate)
! Bruttoverkaufspreis = Nettoverkaufspreis × (1 + Umsatzsteuersatz).

# 5.20
? Which price comes directly from the full cost and the profit rate?
+ Cash price
- Target price
- Net price
- Gross price
! Barverkaufspreis = Selbstkosten × (1 + Gewinnaufschlagssatz).

# 5.21
? How much does the recycled aluminium frame cost, in euros?
= 80
! The frame costs €80.00 per bicycle.

# 5.21
? How high are the total material costs per bicycle, in euros?
= 100
! 80 + 15 + 5 = 100.

# 5.21
? Which two items make up the production costs?
+ Wages and machine costs
- Tyres and paint
- Rent and administration
- Interest and depreciation
! €30 wages + €10 machine costs = €40.

# 5.22
? How much imputed interest falls on one bicycle?
+ €0.50
- €1.00
- €1.50
- €5.00
! €10,000 × 5% / 1,000 bicycles = €0.50.

# 5.22
? How much imputed depreciation falls on one bicycle in the example?
+ €1.00
- €0.50
- €5.00
- €2.00
! €5,000 / 5 years / 1,000 bicycles = €1.00.

# 5.22
? How high are the total overheads per bicycle, in euros?
= 10
! 5 + 3 + 2 = 10.

# 5.23
? What are the total costs per bicycle?
+ €151.50
- €150.00
- €151.00
- €140.00
! 100 + 40 + 10 + 1.50 = 151.50.

# 5.23
? Which cost block is the largest in the bicycle example?
+ Material costs
- Production costs
- Overheads
- Imputed costs
! Material costs are €100 of €151.50.

# 5.24
? What are the annual sales of Cofresco?
+ About €285 million
- About €2.3 billion
- About €6 million
- About €1 billion
! €2.3 billion is the figure for Melitta GmbH & Co. KG.

# 5.24
? In which year was Melitta founded?
= 1908
! It was founded in 1908 by the inventor of the disposable coffee filter.

# 5.25
? What does the Cofresco sheet allocate to cost centres?
+ Overheads
- Customer discounts
- Dividends
- Loan repayments
! The sheet shows the Umlage der Gemeinkosten auf Kostenstellen.

# 5.25
? What does the Cofresco sheet show next to each type of overhead?
+ A distribution key and an amount
- A sales price and a customer
- A supplier and a tax rate
- A legal form and a profit
! Each row has a Verteilungsschlüssel, an amount and shares for cost centres.

# 5.26
? What do cost drivers (Kostentreiber) do?
+ They quantify what causes the costs
- They set the selling price
- They pay the suppliers
- They fix the tax rate
! Kostentreiber quantify the Kostenverursachung.

# 5.26
? Which costs does process costing record?
+ Direct and indirect costs
- Only direct costs
- Only variable costs
- Only indirect costs
! It separates variable and fixed costs, and records direct as well as indirect costs.

# 5.26
? On what does process costing focus?
+ Individual processes in the company
- The legal form
- The share price
- The balance sheet total
! Examples on the slide are ordering, production and customer service.

# 5.27
? What does the detailed view of cost structures make visible?
+ Weak points and potential for improvement
- The best legal form
- Exchange rates
- The market price
! The slide speaks of Schwachstellen und Verbesserungspotenziale.

# 5.27
? To what are costs assigned besides products in process costing?
+ Cost centres
- Exchange rates
- Legal forms
- Competitors
! Assigning costs to Kostenstellen allows a differentiated analysis.

# 5.28
? Which method belongs to the partial cost basis?
+ Multi-stage contribution accounting
- Total cost method
- Cost of sales method
- Overhead costing
! The three Teilkosten methods all work with contributions (Deckungsbeitrag).

# 5.28
? Which two methods use the full cost basis?
+ Total cost and cost of sales method
- Single-stage and multi-stage contribution accounting
- Direct and step-down method
- Inventory and retrograde method
! Vollkostenbasis: Gesamtkostenverfahren and Umsatzkostenverfahren.

# 5.29
? Into which two parts does the chart split sales revenue at first?
+ Variable costs and contribution margin
- Fixed costs and taxes
- Profit and equity
- Materials and wages
! Sales revenue = variable Selbstkosten + Deckungsbeitrag.

# 5.29
? What is contained in the contribution margin in the chart?
+ Fixed costs and profit
- Variable costs and profit
- Only variable costs
- Sales revenue and fixed costs
! The contribution margin covers the fixed costs, and the rest is profit.

# 5.30
? What is the total of the variable costs?
+ €90,000
- €150,000
- €65,000
- €40,000
! 40,000 + 25,000 + 15,000 + 10,000 = 90,000.

# 5.30
? How high are the sales in the contribution example, in euros?
= 150000
! The example starts with sales of €150,000.

# 5.31
? Which fixed cost item is the largest in the example?
+ Salaries
- Rent
- Depreciation
- Other fixed costs
! Salaries are €20,000 of €40,000.

# 5.31
? What is the total of the fixed costs in the example, in euros?
= 40000
! 20,000 + 10,000 + 5,000 + 5,000 = 40,000.

# 5.32
? What is DB I in the example?
+ €60,000
- €20,000
- €40,000
- €90,000
! €150,000 − €90,000 = €60,000.

# 5.32
? What is subtracted in DB II but not in DB I?
+ Specific fixed costs
- Variable costs
- Sales
- Taxes
! DB II = sales − variable costs − specific fixed costs.

# 5.33
? Which line follows the total variable costs in the table?
+ Contribution margin
- Salaries
- Total fixed costs
- Result (EBIT)
! The table shows 90,000 variable costs, then a contribution margin of 60,000.

# 5.33
? What is the final result (EBIT) in the table, in euros?
= 20000
! 60,000 − 40,000 = 20,000.

# 5.34
? Which costs are relevant to a decision?
+ Costs caused only by one alternative
- Costs shared by all alternatives
- All costs of the past
- All fixed costs
! Relevant costs are caused exclusively by one particular alternative.

# 5.34
? Which analysis concerns the depth of production (Leistungstiefe)?
+ Make-or-buy analysis
- Break-even analysis
- Price setting
- Programme planning
! Break-even analysis concerns profit thresholds, make-or-buy the Leistungstiefe.

# 5.35
? Which products are chosen when there is no bottleneck?
+ Those with a positive contribution margin
- Those with the highest price
- Those with the lowest fixed costs
- Those with the longest history
! Ohne Engpass: Kostenträger mit positivem Deckungsbeitrag.

# 5.35
? What counts when there is a bottleneck?
+ Contribution margin per use of the bottleneck
- Sales price alone
- Number of employees
- Total fixed costs
! The contribution is related to the use of the Engpassfaktor.

# 5.36
? What is the long-term lower price limit?
+ Full cost
- Variable costs
- Fixed costs
- Zero
! Langfristige Preisuntergrenze: Selbstkosten.

# 5.36
? What is the short-term lower price limit?
+ Variable costs
- Full cost
- Profit
- Interest
! Kurzfristige Preisuntergrenze: variable Selbstkosten.

# 5.36
? What are upper price limits used for?
+ Negotiations with suppliers
- Tax returns
- Wage talks
- Annual accounts
! They are used in the Beschaffungsbereich.

# 5.37
? What is the denominator of the break-even formula?
+ Price minus variable costs per unit
- Price plus variable costs per unit
- Fixed costs
- Sales revenue
! The formula divides fixed costs by p − kv.

# 5.37
? What does the chart show before the break-even point?
+ Loss
- Profit
- Zero costs
- Zero price
! Total costs lie above sales revenue there.

# 5.38
? What is compared when goods made in-house so far are bought in?
+ Variable costs and offer price
- Fixed costs and wages
- Full cost and tax
- Sales and profit
! Variable Selbstkosten versus Angebotspreis.

# 5.38
? What is added to variable costs for a short-term rise in demand?
+ Contribution margins of products that cannot be produced
- All fixed costs
- The supplier's profit
- Value added tax
! The lost Deckungsbeiträge are added before comparing with the offer price.

# 5.38
? What is used for longer-lasting increases in demand?
+ Investment calculation
- Inventory method
- Step-down method
- Value key
! Länger andauernde Nachfrageerhöhungen: Investitionsrechnung.

# 5.39
? What is the consumption variance in the chart?
+ €7,500
- €12,500
- €20,000
- €10,000
! Actual costs 110,000 − target costs 102,500 = 7,500.

# 5.39
? How high are the target costs (Sollkosten) for 6,000 units, in euros?
= 102500
! The chart gives target costs of €102,500 at 6,000 units.

# 5.39
? Which quantity belongs to the planned costs of €120,000?
+ 8,000 units
- 6,000 units
- 10,000 units
- 12,500 units
! Actual and target costs refer to 6,000 units.
''';

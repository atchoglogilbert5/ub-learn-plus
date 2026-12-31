import '../figure.dart';
import '../figure_kinds.dart';
import '../script.dart';

final bwl9 = lecture(9, r'Procurement, logistics and production', r'''
= 3 | Procurement | Beschaffung
- The subject of procurement is to ensure a supply that meets demand (bedarfsgerechte Versorgung) with the goods that go into the creation of goods and services in the company.

Objects of procurement (Objekte der Beschaffung):
- Raw, auxiliary and operating materials (Roh-, Hilfs- und Betriebsstoffe).
- Finished and unfinished products (fertige und unfertige Erzeugnisse).
- Goods for resale (Waren).
---
A factory may buy material to transform, parts to assemble and finished goods to resell.

= 4 | Goals of procurement | Ziele der Beschaffung
Cost goals (Kostenziele):
- Procurement costs (Beschaffungskosten).
- Material costs (Materialkosten).

Result goals (Ergebnisziele):
- Quality of goods (Güterqualität).
- Readiness to deliver (Lieferbereitschaft).
---
A cheap part is of little use if it arrives after production needs it.

= 5 | Tasks of procurement | Aufgaben der Beschaffung
Strategic procurement (strategische Beschaffung):
- Outsourcing decision (Outsourcing-Entscheidung).
- Number and locations of suppliers (Lieferantenanzahl und -standorte).

Operational procurement (operative Beschaffung):
- Demand planning (Bedarfsplanung).
- Stock planning (Bestandsplanung).
- Ordering policy (Bestellpolitik).
- Supplier policy (Lieferantenpolitik).
---
Choosing a supplier network shapes future options. A stock check guides the next order.

= 6 | Demand planning: ABC analysis | Bedarfsplanung
| Group | Share of quantity (Menge) | Share of value (Wert) |
| A goods (A-Güter) | 10–20% | 60–80% |
| B goods (B-Güter) | 30–40% | 10–20% |
| C goods (C-Güter) | 40–60% | 5–10% |

- The Lorenz curve (Lorenzkurve) shows the share of value (Wertanteil) over the share of quantity (Mengenanteil):

| Group on the curve | Quantity reached | Value reached |
| A goods | 20% | 80% |
| A and B goods | 60% | 95% |
| A, B and C goods | 100% | 100% |

---
A small quantity can represent most of the purchasing value. Compare quantity and value separately.

= 7 | Demand planning: XYZ analysis | Bedarfsplanung
| Group | Course of demand (Bedarfsverlauf) | The chart of material use (Materialverbrauch) over time |
| X goods (X-Güter) | Constant (konstant) | Almost level line |
| Y goods (Y-Güter) | Following a trend or seasonal (trendförmig oder saisonal) | Rising line, or regular waves |
| Z goods (Z-Güter) | Irregular (unregelmäßig) | Uneven peaks and dips |

---
Classify the shape of use over time. A winter peak every year differs from unpredictable spikes.

= 8 | Ordering policies | Bestellpolitiken
- Just-in-time.
- Provision for single orders (Einzelbereitstellung).
- Optimal order quantity (optimale Bestellmenge), after Andler:

$$! q_{opt} = \sqrt{\frac{2\times x_B\times K_f}{k\times k_L}} $$
$$! m_B = \frac{x_B}{q_{opt}} $$

| Symbol | Meaning |
| $q_{opt}$ | Optimal order quantity, units |
| $x_B$ | Quantity needed per year (Bedarfsmenge je Jahr), units |
| $K_f$ | Fixed costs per order (Fixkosten je Bestellung), € |
| $k$ | Purchase price per unit (Einkaufspreis je Stück), € per unit |
| $k_L$ | Interest and storage cost rate (Zins- und Lagerkostensatz), % |

- The cost chart over order quantity q: storage costs (Lagerkosten) rise, ordering costs (Bestellkosten) fall. Total costs (Gesamtkosten) are lowest at the optimal order quantity.
- The small chart orders the policies. q = order quantity, s = reorder level (Bestellpunktbestand), S = target level (Sollniveau), t = order interval (Bestellzeitintervall):

| Order quantity (Bestellmenge) | Fixed interval (Bestellrhythmusverfahren) | Variable interval (Bestellpunktverfahren) |
| Variable | t-S policy | s-S policy |
| Fixed | t-q policy | s-q policy |

- Between the two columns stand the t-s-S policy (variable quantity) and the t-s-q policy (fixed quantity).
---
Use annual demand, fixed cost per order, purchase price per unit and the combined interest and storage rate as a decimal. Larger orders reduce the number of orders but increase stock.

$$! q_{opt}=\sqrt{\frac{2x_B K_f}{k k_L}},\qquad m_B=\frac{x_B}{q_{opt}} $$

Here x is yearly demand, K the fixed cost of an order, k the unit price and the final rate covers interest and storage.

= 9 | Supplier policy: market power portfolio | Lieferantenpolitik
Market power portfolio (Marktmacht-Portfolio):

| Power of supplier (Lieferant) | Power of buyer (Abnehmer) | Strategy |
| High | Low | Emancipation strategy (Emanzipationsstrategie): reduce dependence |
| High | High | Business friends strategy (Geschäftsfreundestrategie): work together as partners |
| Low | Low | Adaptation strategy (Anpassungsstrategie): accept market conditions |
| Low | High | Strategy of using opportunities (Chancenrealisierungsstrategie): make use of market power |

---
Read the supplier's strength vertically and the buyer's horizontally. The same supplier may call for different strategies for different buyers.

= 10 | Supplier policy: products and prices | Lieferantenpolitik
Products (Produkte):
- Range (Sortiment).
- Quality (Qualität).
- Customer service (Kundendienst).
- Research and development skills (F&E-Kompetenz).

Prices and conditions (Preise und Konditionen):
- Price level (Preisniveau).
- Payment conditions (Zahlungsbedingungen).
- Guarantee conditions (Garantiebedingungen).
---
A quote contains more than the unit price. Compare when payment is due and what protection comes with the purchase.

= 11 | Supplier policy: production and company | Lieferantenpolitik
Production (Produktion):
- Capacity (Kapazität).
- Flexibility (Flexibilität).
- Quality assurance (Qualitätssicherung).
- Keeping deadlines (Termintreue).

Company (Unternehmen):
- Reliability (Zuverlässigkeit).
- Location (Standort).
- Market position, supplying competitors (Marktstellung, Belieferung Konkurrenz).
- Financial situation (Finanzsituation).
- Management and shareholders (Management und Anteilseigner).
---
A capable production line and a financially reliable supplier are separate checks.

= 12 | Logistics | Logistik
- The subject of logistics is to secure supply with goods and disposal of goods (Versorgung und Entsorgung) for all areas and all customers of businesses, according to their needs. It does this by changing the spatial, temporal and structural properties of goods.

| Logistics | Spatial change (räumlich) | Temporal change (zeitlich) | Structural change (strukturell) |
| Material logistics (Materiallogistik) | Transport: vehicles, conveyor belts, … | Store: floor storage, shelf storage, … | Pick orders, form loading units, pack |
| Information logistics (Informationslogistik) | Transmit: compact discs, internet, … | Save: hard disks, USB sticks, … | Add, delete: database software, … |
| Passenger logistics (Personenlogistik) | Carry: trains, aeroplanes, … | Wait: railway stations, airports, … | Get in, get out, change |

- The chain in the picture: suppliers → external transport → incoming store (procurement logistics, materials) → internal transport → production store (production logistics, unfinished products) → internal transport → distribution store (distribution logistics, finished products and goods) → external transport → customers.
- Disposal logistics (Entsorgungslogistik): waste, waste water, exhaust air, old products, …
---
Transport changes where a product is. Storage changes when it is available. Sorting changes the composition of a shipment.

= 13 | Cost, time and result goals of logistics | Aufgaben der Logistik
Cost goals (Kostenziele):
- Logistics costs (Logistikkosten).
- Tied-up capital (Kapitalbindung).

Time goals (Zeitziele):
- Lead times (Durchlaufzeiten).
- Right dates (richtige Termine).

Result goals (Ergebnisziele):
- Right places and goods (richtige Orte und Güter).
- Right conditions (richtige Zustände).
---
Fast delivery alone cannot fix a shipment sent to the wrong address.

= 14 | Functions of logistics | Ziele der Logistik
Basic functions (Basisfunktionen):
- Transport (Transportieren).
- Storage (Lagern).

Additional functions (ergänzende Funktionen):
- Handling (Umschlagen).
- Order picking (Kommissionieren).
- Packing (Verpacken).
- Forming loading units (Ladeeinheiten bilden).

The chart shows how loading units are made:
- Goods to pack (Packgüter: piece goods, bulk goods, liquids, gases) + packing material (Packmittel: bags, boxes, bottles, barrels, …) → packages (Packstücke).
- Packages + loading aids (Ladehilfsmittel: pallets, wire mesh boxes, containers, …) → loading units (Ladeeinheiten).
---
Several packed items on one pallet can be handled together.

= 15 | Concepts for controlling logistics | Konzepte zur Steuerung der Logistik
- Conventional control (konventionelle Steuerung): retail (Handel) orders from the manufacturer (Hersteller), and the manufacturer orders from the supplier (Lieferant).
- Supply chain management (SCM): the orders run in the same way. In addition, supplier, manufacturer and retail exchange information about production and sales (Informationsaustausch über Produktion und Absatz).
---
A supplier receiving sales information can see more than the manufacturer's latest order.

= 16 | Logistics systems | Logistiksysteme
Transport systems (Transportsysteme):
- Loading aids (Ladehilfsmittel).
- Means of transport (Transportmittel).

Storage systems (Lagersysteme):
- Storage locations (Lagerstandorte).
- Storage equipment (Lagermittel).

Control systems (Steuerungssysteme):
- Pull principle (Hol-Prinzip).
- Push principle (Bring-Prinzip).

The charts:
- Central control by the push principle: the order goes to a control point. It exchanges orders, feedback and release (Bestellung, Rückkoppelung, Freigabe) with each production step.
- Decentralised control by the pull principle (Kanban-Prinzip): each production step orders from the store or step before it. The material flows the other way.
---
With pull, a receiving stage requests supplies. With push, an upstream plan sends them forward.

= 17 | Logistics systems: an example | Logistiksysteme – ein Beispiel
- The example company is Airbus.
- The pictures show large aircraft parts on a lorry (one is marked “A380”), on a river ship and being loaded, and a finished-looking aircraft on the runway.
---
A very large part needs a compatible vehicle and transfer equipment at every change of transport.

= 18 | Production | Produktion
- The subject of production management (Produktionswirtschaft) is to design and carry out economically the transformation (Transformation) of existing production factors into products, own work (Eigenleistungen) or services (Verrichtungen), using production processes (Produktionsverfahren).
- Production factors (Produktionsfaktoren) are the material and immaterial goods used in production. New goods arise from their use and consumption (Gebrauch und Verbrauch).
- Labour (Arbeit).
- Land (Boden).
- Capital (Kapital).
---
A workshop combines employees, a site and equipment to turn components into a bicycle.

= 19 | Goals of production management | Ziele der Produktionswirtschaft
Cost goals (Kostenziele):
- Production costs (Produktionskosten).
- Manufacturing costs (Herstellkosten).

Time goals (Zeitziele):
- Meeting deadlines (Termineinhaltung).
- Lead times (Durchlaufzeiten).

Result goals (Ergebnisziele):
- Quantities (Stückzahlen).
- Quality (Qualität).

Types of production in the first chart:
- Single production (Einzelproduktion): separate, different cars.
- Series production (Serienproduktion): groups of the same cars.
- Mass production (Massenproduktion): one long row of the same car.

The order penetration point (OPP) separates forecast-driven (prognosegetrieben) from order-driven (auftragsgetrieben) steps:

| Type | Driven by forecast | Driven by order |
| Make to stock (Lagerproduktion) | Procurement, production, assembly | Only after the store |
| Assemble to order (Auftragsmontage) | Procurement, production | Assembly |
| Make to order (Auftragsfertigung) | Procurement | Production, assembly |
| Purchase and make to order (Sonderproduktion) | – | Procurement, production, assembly |

---
Locate the point where a real customer order takes over from forecasts. Earlier involvement allows more of the product to be tailored.

= 20 | Quality assurance | Qualitätssicherung
- Quality (Qualität) is the totality of properties and features of a product that relate to its suitability for meeting given requirements (Erfüllung gegebener Anforderungen).
- Variable test (Variablenprüfung): criteria that can be measured on a scale.
- Attribute test (Attributprüfung): criterion met or not met.
- Full inspection (Vollerhebung).
- Samples (Stichproben).
- Focus on customers, employees and processes, plus constant improvements (ständige Verbesserungen).
---
Measuring a tube's length gives a number. Asking whether the length is acceptable gives a yes or no.

= 21 | Production planning: programme and quantity | Produktionsplanung und -steuerung
| Planning | Actual data (Ist-Daten) | Forecast data (Prognose-Daten) |
| Programme planning (Programmplanung) | Customer orders, stocks of finished products | Sales forecasts, planned capacities |
| Quantity planning (Mengenplanung) | Master data of parts, product structure data, stocks of components | Planned lead times for the individual components of the products |

- Both kinds of planning can be order-driven or forecast-driven (auftrags- und prognosegetrieben).
---
First decide how many bicycles are needed. Then work out how many wheels and other parts remain to be ordered.

= 22 | Production planning: dates, capacity and control | Produktionsplanung und -steuerung
Planning of dates and capacity (Termin- und Kapazitätsplanung):
- Actual data = work plan data (Arbeitsplandaten), equipment data (Betriebsmitteldaten).
- Forecast data = planned lead times of production orders and operations (Plandurchlaufzeiten).
- Forward and backward minimisation (Vorwärts- und Rückwärtsminimierung).

Control (Steuerung):
- Actual data = data on orders, equipment, employees and material.
- Central and decentralised control (zentrale und dezentrale Steuerung).
- The charts show central control by the push principle (Bring-Prinzip) and decentralised control by the pull principle (Hol-Prinzip, Kanban).
---
Start at the earliest available date to find the finish. Start at the deadline and work backwards to find the latest start.

= 23 | An example: bicycles | Ein Beispiel
Company profile (Unternehmensprofil):
- Product: bicycles.
- Production capacity (Produktionskapazität): 200 bicycles per month.
- Current stock (Lagerbestände): 30 bicycles.
- Average demand (durchschnittliche Nachfrage): 150 bicycles per month.

Questions:
- What production quantity (Produktionsmenge) is needed?
- What must you think of when ordering?
- What must you think of in production planning?
---
Distinguish monthly demand from the number of new bikes needed. The answer depends on the desired closing stock.
--- example
How many bikes must be produced? What matters for ordering and planning?
--- solution
#1. Assume all stock can be sold and no ending stock is required. Make 150 − 30 = 120 bikes, or 60% of capacity. To keep 30 bikes at month end, make 150 instead.
#2. Convert planned bikes into parts. Subtract stocks and check delivery times, order sizes and supplier reliability.
#3. Check machine and staff capacity, schedule backwards from delivery and plan quality checks.
--- exam
Winter 2024/25, second sitting, 6b and practice exam 2, 5c. Which part of introductory business administration did you like most, and why is it important?
--- solution
One possible answer is production planning. The bicycle case shows how demand, inventory and capacity work together. Using available stock avoids unnecessary production while keeping delivery promises.
''');

final bwl9Figures = <String, Figure>{
  '9.3:x0': grid(r'Purchasing inputs.', [[r'Raw materials', r'Production'], [r'Merchandise', r'Resale']]),
  '9.4:x0': grid(r'Purchasing goals.', [[r'Costs', r'Purchase and materials'], [r'Results', r'Quality and availability']]),
  '9.5:x0': grid(r'Strategic and daily tasks.', [[r'Strategic', r'Supplier network'], [r'Operational', r'Next order']]),
  '9.6:x0': grid(r'ABC analysis.', [[r'A', r'60–80% of value'], [r'B', r'10–20% of value'], [r'C', r'5–10% of value']]),
  '9.7:x0': grid(r'XYZ analysis.', [[r'X', r'Steady'], [r'Y', r'Trend or season'], [r'Z', r'Irregular']]),
  '9.8:x0': grid(r'Order size and timing.', [[r'Bigger orders', r'Lower order costs'], [r'More stock', r'Higher storage costs']]),
  '9.9:x0': grid(r'Supplier power.', [[r'Strong supplier only', r'Reduce dependence'], [r'Both strong', r'Cooperate'], [r'Both weak', r'Adapt'], [r'Strong buyer only', r'Use leverage']]),
  '9.10:x0': grid(r'Product and price criteria.', [[r'Product', r'Quality and range'], [r'Conditions', r'Price and warranty']]),
  '9.11:x0': grid(r'Supplier capabilities.', [[r'Production', r'Capacity'], [r'Company', r'Financial position']]),
  '9.12:x0': grid(r'Logistics.', [[r'Place', r'Transport'], [r'Time', r'Storage'], [r'Structure', r'Sorting']]),
  '9.13:x0': grid(r'Logistics targets.', [[r'Cost', r'Capital'], [r'Time', r'Deadline'], [r'Result', r'Place and condition']]),
  '9.14:x0': chain(r'Basic and supporting functions.', [(r'Pick', ''), (r'Pack', ''), (r'Load unit', '')], size: 11),
  '9.15:x0': chain(r'Supply chain control.', [(r'Retail', ''), (r'Manufacturer', ''), (r'Supplier', '')], size: 11),
  '9.16:x0': grid(r'Logistics systems.', [[r'Pull', r'Request from next stage'], [r'Push', r'Planned release']]),
  '9.17:x0': grid(r'Transport example.', [[r'Road', r'Heavy vehicle'], [r'Air', r'Cargo aircraft'], [r'Water', r'Vessel']]),
  '9.18:x0': chain(r'Production factors.', [(r'Inputs', ''), (r'Process', ''), (r'Output', '')], size: 11),
  '9.19:x0': grid(r'Production goals.', [[r'Stock', r'Forecast first'], [r'Custom work', r'Customer order first']]),
  '9.20:x0': grid(r'Quality assurance.', [[r'Variable', r'Measured length'], [r'Attribute', r'Pass or fail']]),
  '9.21:x0': grid(r'Programme and quantities.', [[r'1', r'Demand'], [r'2', r'Finished units'], [r'3', r'Parts needed']]),
  '9.22:x0': grid(r'Scheduling and capacity.', [[r'Forward', r'Start to finish'], [r'Backward', r'Deadline to start']]),
  '9.23:x0': grid(r'Bicycle planning.', [[r'Demand', r'150'], [r'Stock', r'30'], [r'New bikes', r'120'], [r'Capacity', r'200']]),
};

const bwl9Questions = r'''
# 9.3
? What does procurement ensure?
+ A supply that meets demand
- A high share price
- A low tax rate
- A new legal form
! Procurement secures bedarfsgerechte Versorgung with goods for creating goods and services.

# 9.3
? Which of these is an object of procurement?
+ Operating materials
- Customer complaints
- Profit reserves
- Share capital
! The objects are raw, auxiliary and operating materials, finished and unfinished products, and goods.

# 9.4
? Which is a result goal of procurement?
+ Quality of goods
- Material costs
- Procurement costs
- Production costs
! Ergebnisziele are Güterqualität and Lieferbereitschaft.

# 9.4
? Which two costs are cost goals of procurement?
+ Procurement costs and material costs
- Wages and taxes
- Interest and rent
- Sales and advertising costs
! Kostenziele: Beschaffungskosten and Materialkosten.

# 9.5
? Which task belongs to strategic procurement?
+ Outsourcing decision
- Stock planning
- Ordering policy
- Demand planning
! Strategic tasks are the outsourcing decision and the number and locations of suppliers.

# 9.5
? Which task belongs to operational procurement?
+ Demand planning
- Outsourcing decision
- Number of suppliers
- Locations of suppliers
! Operational tasks are Bedarfsplanung, Bestandsplanung, Bestellpolitik and Lieferantenpolitik.

# 9.6
? Which goods have the largest share of value?
+ A goods
- B goods
- C goods
- All goods equally
! A goods have 10–20% of the quantity but 60–80% of the value.

# 9.6
? Which share of quantity do C goods have?
+ 40–60%
- 30–40%
- 10–20%
- 5–10%
! C goods make up 40–60% of the quantity and 5–10% of the value.

# 9.6
? What is the curve of value share over quantity share called?
+ Lorenz curve
- S-curve
- Hype cycle
- Cost curve
! The slide labels the chart Lorenzkurve.

# 9.7
? Which goods have constant demand?
+ X goods
- Y goods
- Z goods
- C goods
! X-Güter = konstanter Bedarfsverlauf.

# 9.7
? Which course of demand do Y goods have?
+ Trend or seasonal
- Constant
- Irregular
- None
! Y-Güter = trendförmiger oder saisonaler Bedarfsverlauf.

# 9.7
? Which goods have irregular demand?
+ Z goods
- X goods
- Y goods
- A goods
! Z-Güter = unregelmäßiger Bedarfsverlauf.

# 9.8
? What does $K_f$ stand for in the order quantity formula?
+ Fixed costs per order
- Purchase price per unit
- Quantity needed per year
- Storage cost rate
! $K_f$ = Fixkosten je Bestellung, in euros.

# 9.8
? Where is the optimal order quantity in the cost chart?
+ Where total costs are lowest
- Where storage costs are zero
- Where ordering costs are highest
- Where the quantity is largest
! The blue curve of total costs has its lowest point there.

# 9.8
? Which policy has a fixed interval and a fixed quantity?
+ t-q policy
- s-S policy
- s-q policy
- t-S policy
! t is the fixed order interval and q the fixed order quantity.

# 9.8
? How do ordering costs behave as the order quantity rises?
+ They fall
- They rise
- They stay the same
- They jump up
! In the chart, Bestellkosten fall while Lagerkosten rise.

# 9.9
? Which strategy fits when only the supplier has high market power?
+ Emancipation strategy
- Business friends strategy
- Adaptation strategy
- Strategy of using opportunities
! The buyer should reduce dependence (Abhängigkeit reduzieren).

# 9.9
? What does the business friends strategy mean?
+ Work together as partners
- Reduce dependence
- Accept market conditions
- Make use of market power
! Both sides have high market power, so they cooperate as partners.

# 9.9
? Which strategy fits when only the buyer has high market power?
+ Strategy of using opportunities
- Adaptation strategy
- Emancipation strategy
- Business friends strategy
! Chancenrealisierungsstrategie: Marktmacht ausnutzen.

# 9.10
? Which criterion belongs to prices and conditions?
+ Guarantee conditions
- Range
- Customer service
- Quality
! Preise und Konditionen: price level, payment and guarantee conditions.

# 9.10
? Which criterion belongs to the supplier's products?
+ R&D skills
- Price level
- Payment conditions
- Location
! Produkte: range, quality, customer service and F&E-Kompetenz.

# 9.11
? Which criterion belongs to the supplier's production?
+ Keeping deadlines
- Location
- Financial situation
- Reliability
! Produktion: capacity, flexibility, quality assurance and Termintreue.

# 9.11
? Which criterion belongs to the supplier's company?
+ Financial situation
- Capacity
- Flexibility
- Quality assurance
! Unternehmen: reliability, location, market position, finances, management and shareholders.

# 9.12
? Which three properties of goods does logistics change?
+ Spatial, temporal and structural
- Legal, fiscal and social
- Fixed, variable and mixed
- Price, brand and status
! Logistics changes räumliche, zeitliche und strukturelle Eigenschaften.

# 9.12
? What is the temporal change in information logistics?
+ Saving
- Transmitting
- Deleting
- Carrying
! Information is saved, for example on hard disks and USB sticks.

# 9.12
? Which kind of logistics deals with waste and old products?
+ Disposal logistics
- Procurement logistics
- Production logistics
- Distribution logistics
! Entsorgungslogistik covers waste, waste water, exhaust air and old products.

# 9.13
? Which is a time goal of logistics?
+ Lead times
- Tied-up capital
- Right places
- Right conditions
! Zeitziele: Durchlaufzeiten and richtige Termine.

# 9.13
? To which group does tied-up capital (Kapitalbindung) belong?
+ Cost goals
- Time goals
- Result goals
- Quality goals
! Kostenziele: Logistikkosten and Kapitalbindung.

# 9.14
? Which two are basic functions of logistics?
+ Transport and storage
- Handling and packing
- Order picking and packing
- Buying and selling
! Basisfunktionen: Transportieren and Lagern.

# 9.14
? What do packages and loading aids form together?
+ Loading units
- Piece goods
- Packing material
- Bulk goods
! Packstücke + Ladehilfsmittel → Ladeeinheiten.

# 9.14
? Which item is a loading aid (Ladehilfsmittel)?
+ Pallet
- Bottle
- Bag
- Barrel
! Pallets, wire mesh boxes and containers are loading aids. Bags and bottles are Packmittel.

# 9.15
? What does supply chain management add to conventional control?
+ Exchange of information on production and sales
- More orders by letter
- A second manufacturer
- Fewer customers
! SCM links supplier, manufacturer and retail by Informationsaustausch.

# 9.15
? From whom does retail order in conventional control?
+ The manufacturer
- The supplier
- The customer
- The bank
! The orders run from retail to manufacturer to supplier.

# 9.16
? Which principle does Kanban follow?
+ Pull principle
- Push principle
- Central control
- Conventional control
! Dezentrale Steuerung nach dem Hol-Prinzip (Kanban-Prinzip).

# 9.16
? Where does the order go under the push principle?
+ To a central control point
- To the step before
- To the store
- To the supplier's bank
! Zentrale Steuerung nach dem Bring-Prinzip uses one Steuerung.

# 9.16
? What belongs to storage systems?
+ Storage locations and equipment
- Means of transport
- Pull principle
- Loading aids
! Lagersysteme: Lagerstandorte and Lagermittel.

# 9.17
? Which company is the example for logistics systems?
+ Airbus
- Nokia
- Melitta
- TUI
! The slide shows the Airbus logo.

# 9.17
? Which means of transport for aircraft parts can be seen?
+ Lorry and ship
- Bicycle and tram
- Only a train
- Only a pipeline
! The pictures show parts on a lorry and on a river ship.

# 9.18
? Which three production factors does the slide list?
+ Labour, land and capital
- Price, place and product
- Cost, time and quality
- Sales, stock and staff
! Arbeit, Boden, Kapital.

# 9.18
? What does production transform?
+ Existing production factors
- Customer wishes only
- Profits
- Taxes
! Production factors are transformed into products, own work or services.

# 9.18
? How do new goods arise from production factors?
+ Through their use and consumption
- Through storage only
- Through sale
- Through advertising
! The slide says durch deren Gebrauch und Verbrauch.

# 9.19
? In which type is only assembly driven by the order?
+ Assemble to order
- Make to stock
- Make to order
- Purchase and make to order
! In Auftragsmontage, the order penetration point lies before assembly.

# 9.19
? In which type are procurement, production and assembly all driven by the order?
+ Purchase and make to order
- Make to stock
- Assemble to order
- Make to order
! In Sonderproduktion, no step is driven by a forecast.

# 9.19
? What does OPP stand for?
+ Order penetration point
- Optimal purchase price
- Operating profit plan
- Open production process
! The note on the slide reads OPP = Order-Penetration-Point.

# 9.19
? Which is a time goal of production management?
+ Meeting deadlines
- Quality
- Manufacturing costs
- Quantities
! Zeitziele: Termineinhaltung and Durchlaufzeiten.

# 9.20
? Which test only asks whether a criterion is met or not?
+ Attribute test
- Variable test
- Full inspection
- Sample
! Attributprüfung: Kriterium erfüllt oder nicht.

# 9.20
? Which criteria does the variable test use?
+ Criteria measurable on a scale
- Yes or no criteria
- Criteria of the tax office
- Customer names
! Variablenprüfung: values can be measured on a scale.

# 9.20
? To what do the properties in the definition of quality relate?
+ Suitability for meeting given requirements
- The price of the product
- The age of the company
- The number of employees
! The definition speaks of Eignung zur Erfüllung gegebener Anforderungen.

# 9.21
? Which data are actual data in programme planning?
+ Customer orders
- Sales forecasts
- Planned capacities
- Planned lead times
! Ist-Daten: Kundenaufträge and Bestände an Enderzeugnissen.

# 9.21
? Which planning uses product structure data?
+ Quantity planning
- Programme planning
- Control
- Capacity planning
! Mengenplanung uses Teilestammdaten, Erzeugnisstrukturdaten and Komponentenbestände.

# 9.22
? Which actual data does the planning of dates and capacity use?
+ Work plan and equipment data
- Sales forecasts
- Customer complaints
- Planned capacities
! Ist-Daten = Arbeitsplandaten, Betriebsmitteldaten.

# 9.22
? Which two kinds of control does production planning name?
+ Central and decentralised
- Forward and backward
- Variable and attribute
- Strategic and legal
! Steuerung: zentrale und dezentrale Steuerung.

# 9.23
? How many bicycles must be produced to meet one month's demand if the stock is used up?
= 120
! Demand 150 − stock 30 = 120 bicycles, which is below the capacity of 200.

# 9.23
? What is the production capacity in the bicycle example, in bicycles per month?
= 200
! The company profile gives 200 bicycles per month.

# 9.23
? How large is the average monthly demand in the example?
+ 150 bicycles
- 30 bicycles
- 200 bicycles
- 120 bicycles
! The average demand is 150 bicycles, the current stock is 30.
''';

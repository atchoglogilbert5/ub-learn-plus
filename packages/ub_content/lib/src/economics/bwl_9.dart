import '../figure.dart';
import '../figure_kinds.dart';
import '../script.dart';

final bwl9 = lecture(9, r'Procurement, logistics and production', r'''
= 3 | Purchasing inputs | Beschaffung
- Procurement supplies the goods needed for operations. These include raw materials, auxiliary materials, operating supplies, finished and unfinished products and merchandise.
- Procurement (Beschaffung)
---
A factory may buy material to transform, parts to assemble and finished goods to resell.

= 4 | Purchasing goals | Ziele der Beschaffung
- Cost goals concern purchasing and material costs. Result goals concern quality and readiness to deliver.
- Delivery readiness (Lieferbereitschaft)
---
A cheap part is of little use if it arrives after production needs it.

= 5 | Strategic and daily tasks | Aufgaben der Beschaffung
- Strategic decisions concern outsourcing, supplier numbers and locations. Daily tasks cover requirements, stocks, ordering and supplier policy.
- Inventory planning (Bestandsplanung)
---
Choosing a supplier network shapes future options. A stock check guides the next order.

= 6 | ABC analysis | Bedarfsplanung
- A goods account for 10–20% of quantity and 60–80% of value. B goods account for 30–40% and 10–20%. C goods account for 40–60% and 5–10%. The Lorenz curve plots cumulative shares.
- Share of value (Wertanteil)
---
A small quantity can represent most of the purchasing value. Compare quantity and value separately.

= 7 | XYZ analysis | Bedarfsplanung
- X goods have steady demand, Y goods trend or follow a season and Z goods have irregular demand.
- Demand pattern (Bedarfsverlauf)
---
Classify the shape of use over time. A winter peak every year differs from unpredictable spikes.

= 8 | Order size and timing | Bestellpolitiken
- The slide lists just-in-time and individual provision. Ordering intervals and quantities may be fixed or variable. The best order size balances falling ordering costs and rising storage costs. Divide yearly demand by optimal quantity to get orders per year.
- Optimal order quantity (Optimale Bestellmenge)
---
Use annual demand, fixed cost per order, purchase price per unit and the combined interest and storage rate as a decimal. Larger orders reduce the number of orders but increase stock.
$$! q_{opt}=\sqrt{\frac{2x_B K_f}{k k_L}},\qquad m_B=\frac{x_B}{q_{opt}} $$

Here x is yearly demand, K the fixed cost of an order, k the unit price and the final rate covers interest and storage.

= 9 | Supplier power | Lieferantenpolitik
- Compare supplier and buyer market power. When the supplier alone is strong, reduce dependence. When both are strong, cooperate. When both are weak, adapt to market conditions. When only the buyer is strong, use that advantage.
- Market power (Marktmacht)
---
Read the supplier's strength vertically and the buyer's horizontally. The same supplier may call for different strategies for different buyers.

= 10 | Product and price criteria | Lieferantenpolitik
- Review range, quality, service and research competence. Compare price levels, payment terms and guarantees.
- Payment conditions (Zahlungsbedingungen)
---
A quote contains more than the unit price. Compare when payment is due and what protection comes with the purchase.

= 11 | Supplier capabilities | Lieferantenpolitik
- Assess capacity, flexibility, quality assurance and punctuality. Review reliability, location, market position, deliveries to competitors, finances, management and owners.
- Punctuality (Termintreue)
---
A capable production line and a financially reliable supplier are separate checks.

= 12 | Logistics | Logistik
- Logistics meets supply and disposal needs by changing the location, timing or structure of goods. It includes materials, information and financial flows.
- Material flow (Materiallogistik)
---
Transport changes where a product is. Storage changes when it is available. Sorting changes the composition of a shipment.

= 13 | Logistics targets | Aufgaben der Logistik
- Consider logistics cost and tied-up capital, throughput times and correct dates. Deliver the right items to the right places in the right condition.
- Capital tied up (Kapitalbindung)
---
Fast delivery alone cannot fix a shipment sent to the wrong address.

= 14 | Basic and supporting functions | Ziele der Logistik
- Transport and storage are basic functions. Handling, picking items, packing and building load units support them. Goods and loading aids combine into a load unit.
- Order picking (Kommissionieren)
---
Several packed items on one pallet can be handled together.

= 15 | Supply chain control | Konzepte zur Steuerung der Logistik
- In conventional control, orders pass from retail to manufacturer to supplier. Supply chain management adds information exchange about production and sales.
- Information exchange (Informationsaustausch)
---
A supplier receiving sales information can see more than the manufacturer's latest order.

= 16 | Logistics systems | Logistiksysteme
- Transport systems involve loading aids and vehicles. Storage systems involve sites and equipment. Control systems use pull or push principles.
- Pull principle (Hol-Prinzip)
---
With pull, a receiving stage requests supplies. With push, an upstream plan sends them forward.

= 17 | Transport example | Logistiksysteme – ein Beispiel
- The pictures show large aircraft sections transported by road, in a cargo aircraft and by water, with loading between stages.
- Means of transport (Transportmittel)
---
A very large part needs a compatible vehicle and transfer equipment at every change of transport.

= 18 | Production factors | Produktion
- Production organises the economic transformation of resources into products, properties or activities. Both material and immaterial goods enter production. The factors shown are labour, land and capital.
- Production factors (Produktionsfaktoren)
---
A workshop combines employees, a site and equipment to turn components into a bicycle.

= 19 | Production goals | Ziele der Produktionswirtschaft
- Check production and manufacturing costs, deadlines and throughput times, quantities and quality. The diagrams distinguish making for stock, assembly to order, production to order and custom work.
- Throughput time (Durchlaufzeit)
---
Locate the point where a real customer order takes over from forecasts. Earlier involvement allows more of the product to be tailored.

= 20 | Quality assurance | Qualitätssicherung
- Quality measures suitability for requirements. Variable tests use a measurement scale. Attribute tests check pass or fail. Inspect all units or a sample. Focus on customers, staff and processes and keep improving.
- Sample (Stichprobe)
---
Measuring a tube's length gives a number. Asking whether the length is acceptable gives a yes or no.

= 21 | Programme and quantities | Produktionsplanung und -steuerung
- Programme planning uses orders, finished stock, sales forecasts and planned capacity. Quantity planning uses part records, product structure, component stocks and planned lead times. Both can follow orders or forecasts.
- Quantity planning (Mengenplanung)
---
First decide how many bicycles are needed. Then work out how many wheels and other parts remain to be ordered.

= 22 | Scheduling and capacity | Produktionsplanung und -steuerung
- Use work plans, equipment data and planned processing times for jobs and operations. Schedule forwards or backwards. Central or local control uses actual data on jobs, equipment, staff and material.
- Backward scheduling (Rückwärtsterminierung)
---
Start at the earliest available date to find the finish. Start at the deadline and work backwards to find the latest start.

= 23 | Bicycle planning | Ein Beispiel
- A bicycle manufacturer can produce 200 bikes per month. It has 30 in stock and average monthly demand of 150. Determine production needs and what to consider when ordering and planning.
- Production capacity (Produktionskapazität)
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
? Which slide topic fits this description? Procurement supplies the goods needed for operations.
+ Purchasing inputs
- Supplier power
- ABC analysis
- Product and price criteria
! Procurement supplies the goods needed for operations. These include raw materials, auxiliary materials, operating supplies, finished and unfinished products and merchandise.

# 9.3
? In purchasing inputs, what does “Beschaffung” mean?
+ Procurement
- Market power
- Information exchange
- Capital tied up
! A factory may buy material to transform, parts to assemble and finished goods to resell.

# 9.4
? Which slide topic fits this description? Cost goals concern purchasing and material costs.
+ Purchasing goals
- Supplier power
- Quality assurance
- Order size and timing
! Cost goals concern purchasing and material costs. Result goals concern quality and readiness to deliver.

# 9.4
? In purchasing goals, what does “Lieferbereitschaft” mean?
+ Delivery readiness
- Pull principle
- Backward scheduling
- Demand pattern
! A cheap part is of little use if it arrives after production needs it.

# 9.5
? Which slide topic fits this description? Strategic decisions concern outsourcing, supplier numbers and locations.
+ Strategic and daily tasks
- Supply chain control
- Purchasing inputs
- ABC analysis
! Strategic decisions concern outsourcing, supplier numbers and locations. Daily tasks cover requirements, stocks, ordering and supplier policy.

# 9.5
? In strategic and daily tasks, what does “Bestandsplanung” mean?
+ Inventory planning
- Punctuality
- Optimal order quantity
- Order picking
! Choosing a supplier network shapes future options. A stock check guides the next order.

# 9.6
? Which slide topic fits this description? A goods account for 10–20% of quantity and 60–80% of value.
+ ABC analysis
- Bicycle planning
- Programme and quantities
- Production factors
! A goods account for 10–20% of quantity and 60–80% of value. B goods account for 30–40% and 10–20%. C goods account for 40–60% and 5–10%. The Lorenz curve plots cumulative shares.

# 9.6
? In abc analysis, what does “Wertanteil” mean?
+ Share of value
- Throughput time
- Procurement
- Material flow
! A small quantity can represent most of the purchasing value. Compare quantity and value separately.

# 9.7
? Which slide topic fits this description? X goods have steady demand, Y goods trend or follow a season and Z goods have irregular demand.
+ XYZ analysis
- Programme and quantities
- Supplier capabilities
- Supply chain control
! X goods have steady demand, Y goods trend or follow a season and Z goods have irregular demand.

# 9.7
? In xyz analysis, what does “Bedarfsverlauf” mean?
+ Demand pattern
- Optimal order quantity
- Inventory planning
- Quantity planning
! Classify the shape of use over time. A winter peak every year differs from unpredictable spikes.

# 9.8
? Which slide topic fits this description? The slide lists just-in-time and individual provision.
+ Order size and timing
- Strategic and daily tasks
- Supplier power
- Production factors
! The slide lists just-in-time and individual provision. Ordering intervals and quantities may be fixed or variable. The best order size balances falling ordering costs and rising storage costs. Divide yearly demand by optimal quantity to get orders per year.

# 9.8
? In order size and timing, what does “Optimale Bestellmenge” mean?
+ Optimal order quantity
- Sample
- Demand pattern
- Information exchange
! Use annual demand, fixed cost per order, purchase price per unit and the combined interest and storage rate as a decimal. Larger orders reduce the number of orders but increase stock.

# 9.9
? Which slide topic fits this description? Compare supplier and buyer market power.
+ Supplier power
- Strategic and daily tasks
- ABC analysis
- Bicycle planning
! Compare supplier and buyer market power. When the supplier alone is strong, reduce dependence. When both are strong, cooperate. When both are weak, adapt to market conditions. When only the buyer is strong, use that advantage.

# 9.9
? In supplier power, what does “Marktmacht” mean?
+ Market power
- Material flow
- Quantity planning
- Pull principle
! Read the supplier's strength vertically and the buyer's horizontally. The same supplier may call for different strategies for different buyers.

# 9.10
? Which slide topic fits this description? Review range, quality, service and research competence.
+ Product and price criteria
- Purchasing goals
- Basic and supporting functions
- Logistics systems
! Review range, quality, service and research competence. Compare price levels, payment terms and guarantees.

# 9.10
? In product and price criteria, what does “Zahlungsbedingungen” mean?
+ Payment conditions
- Production factors
- Delivery readiness
- Punctuality
! A quote contains more than the unit price. Compare when payment is due and what protection comes with the purchase.

# 9.11
? Which slide topic fits this description? Assess capacity, flexibility, quality assurance and punctuality.
+ Supplier capabilities
- XYZ analysis
- Quality assurance
- Purchasing goals
! Assess capacity, flexibility, quality assurance and punctuality. Review reliability, location, market position, deliveries to competitors, finances, management and owners.

# 9.11
? In supplier capabilities, what does “Termintreue” mean?
+ Punctuality
- Backward scheduling
- Delivery readiness
- Optimal order quantity
! A capable production line and a financially reliable supplier are separate checks.

# 9.12
? Which slide topic fits this description? Logistics meets supply and disposal needs by changing the location, timing or structure of goods.
+ Logistics
- Strategic and daily tasks
- Order size and timing
- Supplier capabilities
! Logistics meets supply and disposal needs by changing the location, timing or structure of goods. It includes materials, information and financial flows.

# 9.12
? In logistics, what does “Materiallogistik” mean?
+ Material flow
- Quantity planning
- Production capacity
- Sample
! Transport changes where a product is. Storage changes when it is available. Sorting changes the composition of a shipment.

# 9.13
? Which slide topic fits this description? Consider logistics cost and tied-up capital, throughput times and correct dates.
+ Logistics targets
- Product and price criteria
- Supplier capabilities
- Order size and timing
! Consider logistics cost and tied-up capital, throughput times and correct dates. Deliver the right items to the right places in the right condition.

# 9.13
? In logistics targets, what does “Kapitalbindung” mean?
+ Capital tied up
- Information exchange
- Optimal order quantity
- Backward scheduling
! Fast delivery alone cannot fix a shipment sent to the wrong address.

# 9.14
? Which slide topic fits this description? Transport and storage are basic functions.
+ Basic and supporting functions
- Scheduling and capacity
- Bicycle planning
- Supplier capabilities
! Transport and storage are basic functions. Handling, picking items, packing and building load units support them. Goods and loading aids combine into a load unit.

# 9.14
? In basic and supporting functions, what does “Kommissionieren” mean?
+ Order picking
- Share of value
- Demand pattern
- Inventory planning
! Several packed items on one pallet can be handled together.

# 9.15
? Which slide topic fits this description? In conventional control, orders pass from retail to manufacturer to supplier.
+ Supply chain control
- Production goals
- Order size and timing
- Logistics systems
! In conventional control, orders pass from retail to manufacturer to supplier. Supply chain management adds information exchange about production and sales.

# 9.15
? In supply chain control, what does “Informationsaustausch” mean?
+ Information exchange
- Procurement
- Material flow
- Punctuality
! A supplier receiving sales information can see more than the manufacturer's latest order.

# 9.16
? Which slide topic fits this description? Transport systems involve loading aids and vehicles.
+ Logistics systems
- Strategic and daily tasks
- Order size and timing
- Logistics
! Transport systems involve loading aids and vehicles. Storage systems involve sites and equipment. Control systems use pull or push principles.

# 9.16
? In logistics systems, what does “Hol-Prinzip” mean?
+ Pull principle
- Demand pattern
- Sample
- Punctuality
! With pull, a receiving stage requests supplies. With push, an upstream plan sends them forward.

# 9.17
? Which slide topic fits this description? The pictures show large aircraft sections transported by road, in a cargo aircraft and by water, with loading between stages.
+ Transport example
- Bicycle planning
- Scheduling and capacity
- Supplier power
! The pictures show large aircraft sections transported by road, in a cargo aircraft and by water, with loading between stages.

# 9.17
? In transport example, what does “Transportmittel” mean?
+ Means of transport
- Capital tied up
- Quantity planning
- Production factors
! A very large part needs a compatible vehicle and transfer equipment at every change of transport.

# 9.18
? Which slide topic fits this description? Production organises the economic transformation of resources into products, properties or activities.
+ Production factors
- Supplier capabilities
- Strategic and daily tasks
- ABC analysis
! Production organises the economic transformation of resources into products, properties or activities. Both material and immaterial goods enter production. The factors shown are labour, land and capital.

# 9.18
? In production factors, what does “Produktionsfaktoren” mean?
+ Production factors
- Optimal order quantity
- Procurement
- Production capacity
! A workshop combines employees, a site and equipment to turn components into a bicycle.

# 9.19
? Which slide topic fits this description? Check production and manufacturing costs, deadlines and throughput times, quantities and quality.
+ Production goals
- Transport example
- Quality assurance
- Scheduling and capacity
! Check production and manufacturing costs, deadlines and throughput times, quantities and quality. The diagrams distinguish making for stock, assembly to order, production to order and custom work.

# 9.19
? In production goals, what does “Durchlaufzeit” mean?
+ Throughput time
- Production factors
- Payment conditions
- Sample
! Locate the point where a real customer order takes over from forecasts. Earlier involvement allows more of the product to be tailored.

# 9.20
? Which slide topic fits this description? Quality measures suitability for requirements.
+ Quality assurance
- Supplier capabilities
- XYZ analysis
- Basic and supporting functions
! Quality measures suitability for requirements. Variable tests use a measurement scale. Attribute tests check pass or fail. Inspect all units or a sample. Focus on customers, staff and processes and keep improving.

# 9.20
? In quality assurance, what does “Stichprobe” mean?
+ Sample
- Pull principle
- Demand pattern
- Share of value
! Measuring a tube's length gives a number. Asking whether the length is acceptable gives a yes or no.

# 9.21
? Which slide topic fits this description? Programme planning uses orders, finished stock, sales forecasts and planned capacity.
+ Programme and quantities
- Logistics targets
- XYZ analysis
- Scheduling and capacity
! Programme planning uses orders, finished stock, sales forecasts and planned capacity. Quantity planning uses part records, product structure, component stocks and planned lead times. Both can follow orders or forecasts.

# 9.21
? In programme and quantities, what does “Mengenplanung” mean?
+ Quantity planning
- Optimal order quantity
- Pull principle
- Material flow
! First decide how many bicycles are needed. Then work out how many wheels and other parts remain to be ordered.

# 9.22
? Which slide topic fits this description? Use work plans, equipment data and planned processing times for jobs and operations.
+ Scheduling and capacity
- XYZ analysis
- Supplier capabilities
- Supplier power
! Use work plans, equipment data and planned processing times for jobs and operations. Schedule forwards or backwards. Central or local control uses actual data on jobs, equipment, staff and material.

# 9.22
? In scheduling and capacity, what does “Rückwärtsterminierung” mean?
+ Backward scheduling
- Quantity planning
- Pull principle
- Inventory planning
! Start at the earliest available date to find the finish. Start at the deadline and work backwards to find the latest start.

# 9.23
? Which slide topic fits this description? A bicycle manufacturer can produce 200 bikes per month.
+ Bicycle planning
- Quality assurance
- Supplier capabilities
- Transport example
! A bicycle manufacturer can produce 200 bikes per month. It has 30 in stock and average monthly demand of 150. Determine production needs and what to consider when ordering and planning.

# 9.23
? In bicycle planning, what does “Produktionskapazität” mean?
+ Production capacity
- Inventory planning
- Information exchange
- Pull principle
! Distinguish monthly demand from the number of new bikes needed. The answer depends on the desired closing stock.
''';

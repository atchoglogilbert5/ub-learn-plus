import '../figure.dart';
import '../figure_kinds.dart';
import '../script.dart';

final vwl5 = lecture(5, r'Coordination', r'''
= 2 | Everyday problem: the lecture | Alltägliche Koordinationsprobleme
- You have arranged to meet your friend in front of the lecture hall, but you are late.
- Should you wait because your friend is late too? Or do you go into the lecture alone and sit there alone?
---
The best choice depends on an action you cannot observe yet.

= 3 | Everyday problem: the study group | Lerngruppe
- You arrange a study group (Lerngruppe) to discuss the homework.
- Do you prepare solutions in order to discuss them? Or do you come unprepared to discuss approaches to a solution?
---
Preparing together gives the group material to discuss. When everyone relies on someone else there may be no solution to share.

= 4 | Everyday problem: the film evening | Netflix-Abend
- You meet a fellow student for a Netflix evening.
- What do you bring?
---
If both choose the same item, another item might be missing. A short agreement can coordinate the choices.

= 5 | Economic coordination problems | Wirtschaftliche Koordinationsprobleme
- Which technology standard (Technologiestandard) should be used? Coordination on a common standard? (Example: USB-C)
- Release date for films, software, devices? Competition (Konkurrenz)? Complements (Komplemente)?
- Environmental protection (Umweltschutz): higher costs of environmental measures if others do not take part?
---
A common standard helps products work together. Firms may prefer different release dates to avoid direct clashes.

= 6 | The coordination problem | Themen für heute
- Coordination problem: the success of one's own action depends on the behaviour of others.
- Reminder of Adam Smith: individual optimisation leads to a socially optimal market outcome. Or does it?
- Coordination and market failure (Marktversagen).
- Institutions and political measures.
---
Check what is best for each person and what happens when everyone makes that choice.

= 7 | The invisible hand | Die unsichtbare Hand des Marktes
Idea of classical microeconomics (Adam Smith):
- Small market participants (kleine Marktakteure): individual behaviour cannot influence the market.
- Main theorem of welfare economics (Hauptsatz der Wohlfahrtsökonomik): if all optimise individually, the social optimum is reached automatically.
- An intervention in the market could not make anyone better off without making someone else worse off.
---
An individual seller treats price as fixed when planning its own quantity.

= 8 | The problem with large participants | Große Firmen
- Problem: there are situations in which the action of one participant does influence the market. Example: large companies.
- Then individual optimisation no longer leads to the social optimum.
- In abstract terms: individual optimisation leads to an equilibrium (Gleichgewicht), although coordination on a better level would be possible.
---
If one firm's output changes price, its decision can also affect every other supplier.

= 9 | Example: oil production | Beispiel: Ölfördermengen
The oil price depends on:
- demand: higher demand → higher price,
- supply: higher supply → lower price.

- Saudi Arabia and Venezuela both produce such large quantities of crude oil that their output (Fördermenge) influences the price.
- Reducing production (Ölverknappung) could raise the price so strongly that profit rises.
- The profit of both countries depends (through the market price) on the behaviour of the other country.
---
Each country earns revenue at a price influenced by the production choices of both.

= 10-14 | Oil payoff table | Auszahlungen (Saudi-Arabien, Venezuela)
The slide shows profits as dollar signs. Here the numbers count the dollar signs, first Saudi Arabia, then Venezuela:

| Saudi Arabia (rows), Venezuela (columns) | High output (hohe Fördermenge) | Low output (geringe Fördermenge) |
| High output | 2 , 2 | 4 , 1 |
| Low output | 1 , 4 | 3 , 3 |

- If both restrict production, price and profit are high (3, 3).
- If both produce large quantities, the price is much lower, which reduces profit (2, 2).
- If Venezuela produces little but Saudi Arabia a lot, the market price is in between. Saudi Arabia makes high profits, because it sells a large quantity at a middle price. Venezuela's profit is small, because it sells a small quantity at a middle price (4, 1).
- If Saudi Arabia produces little and Venezuela a lot, the situation is reversed (1, 4).
---
When only one country restricts supply the other benefits most from selling more at the intermediate price.

= 15 | Equilibrium versus efficiency | Gleichgewicht versus Effizienz
| Saudi Arabia (rows), Venezuela (columns) | High output | Low output |
| High output | 2 , 2 | 4 , 1 |
| Low output | 1 , 4 | 3 , 3 |

- For both countries it is optimal to produce a lot, because 2 > 1 and 4 > 3.
- But individual optimisation does not lead to an efficient market outcome!
---
The individual incentive to increase output moves both countries from three each to two each.

= 16 | Individual versus social optimum | Das Koordinationsproblem
If the assumption of perfect competition no longer holds, Adam Smith's idea becomes invalid:
- Individual optimisation can lead to inefficiencies (Ineffizienzen).
- The reason is “externalities” (Externalitäten): the behaviour of one market participant influences the profit of the others.
- But “rational” market participants are not interested in how their own behaviour influences the others …
- Microeconomics with “interactive” decisions: game theory (Spieltheorie).
---
Compare the oil outcomes. Each producer's extra output also lowers the price received by the other.

= 17 | Prisoner's dilemma: the story | Gefangenendilemma
- Two bank robbers, Alex and Bob, are caught while fleeing.
- But the evidence is thin: without a confession (Geständnis) there is only a ticket for speeding.

The police officer puts them in different rooms and offers each a deal:
- If A confesses and B does not, A goes free and B is locked up for a very long time (and the other way round).
- If both confess, both go to prison for a few years.
---
The offer makes cooperation risky because neither can control the other's response.

= 18-22 | Prisoner's dilemma: the payoffs | Gestehen und Abstreiten
Payoffs (Auszahlungen) for Alex first, then Bob:

| Alex (rows), Bob (columns) | Confess (gestehen) | Deny (abstreiten) |
| Confess | −5 , −5 | 0 , −10 |
| Deny | −10 , 0 | −1 , −1 |

- If both deny, there is the ticket (−1, −1).
- If Alex confesses and Bob does not, Bob goes to prison for a long time and Alex goes free (0, −10).
- If Bob confesses and Alex does not, Alex goes to prison for a long time and Bob goes free (−10, 0).
- If both confess, both must go to prison for a few years, but not as many (−5, −5).
---
Fix Bob's choice and compare Alex's outcomes. Reverse the roles for Bob. Going free beats a ticket, and a shorter sentence beats a longer one.

= 23 | Prisoner's dilemma: the result | Individuelle Optimierung im Dilemma
| Alex (rows), Bob (columns) | Confess | Deny |
| Confess | −5 , −5 | 0 , −10 |
| Deny | −10 , 0 | −1 , −1 |

Individual optimisation:
- For each of them it is optimal to confess.
- But this is not efficient!
---
Both receive prison terms even though both denying would have meant two tickets.

= 24 | Several “optimal” results | Andere Koordinationsprobleme
- Alex and Chris have arranged to meet in the evening.
- Unfortunately they did not fix the place, and there are two possibilities: their regular pub (Stammkneipe, preferred by Alex) or the opera (Oper, preferred by Chris).
- For both, the most important thing is to meet at all.
- Of course, neither has a mobile phone or any other way to communicate.
---
Each must predict the other's destination. There are two ways to meet and two ways to miss each other.

= 25-26 | Pub or opera: the payoffs | Auszahlungen (Alex, Chris)
| Alex (rows), Chris (columns) | Pub (Kneipe) | Opera (Oper) |
| Pub | 4 , 3 | 1 , 1 |
| Opera | 0 , 0 | 3 , 4 |

- If both go to the pub or both go to the opera, they are happy. Alex is happier about the pub, Chris is happier about the opera.
- If they go to different places, they are less happy. But Alex would rather be in the pub and Chris would rather be in the opera.
---
Their interests partly agree. They want to meet but disagree about where.

= 27 | Coordination can fail | Fehlkoordination
| Alex (rows), Chris (columns) | Pub | Opera |
| Pub | 4 , 3 | 1 , 1 |
| Opera | 0 , 0 | 3 , 4 |

- The optimal behaviour depends on the other person!
- Failed coordination (Fehlkoordination) is possible!
---
Unlike the confession example, choosing one fixed action regardless of the other person's choice cannot guarantee the best response.

= 28 | Experiment: traffic | Experiment: Verkehr
- All of you (and only you) want to travel from Augsburg to Berlin. There are several routes.
- Route X is very well built, but makes a small detour.
- Route Y is direct and therefore faster, but prone to traffic jams (Staus) if too many people drive on it.
---
The quick route can become slow precisely because many drivers expect it to be quick.

= 29 | Common resources | Allgemeingüter
Roads (in Germany) are common resources (Allgemeingüter):
- Nobody is excluded from using them (keine Ausschließbarkeit).
- But their usability is limited (Rivalität).
- This can lead to overuse (Übernutzung).

A similar problem exists with resources such as:
- clean air, clean water,
- international fishing grounds,
- common land (Allmende).
---
A driver entering a queue can lengthen the journey for people behind them.

= 30 | Public goods | Öffentliche Güter
Unlike common resources, public goods (öffentliche Güter) have no rivalry:
- Nobody can be excluded from using them.
- Use by one person has no effect on usability by others.

Examples:
- Flood protection (Hochwasserschutz).
- National defence (Landesverteidigung).

- Problem: free riders!
---
A person can benefit from protection even without helping to pay for it. Another beneficiary does not use up the protection.

= 31 | What both have in common | Aufgabe von Volkswirten
- More on public goods follows in a later lecture.

Relevant for today:
- With common resources as well as public goods, individually optimal and socially optimal decisions differ.
- Task of economists: working out ways to restore efficiency (Effizienz wiederherstellen).
---
For a shared road the issue is use. For flood protection the issue is who contributes to provision.

= 32 | Solving coordination problems | Aufgabe der (Wirtschafts-)Politik
Not regulating markets with coordination problems leads to inefficiencies:
- Overuse of resources (Übernutzung).
- Too little investment (Unterinvestition) in education, defence, infrastructure.
- Overproduction with negative externalities.
- Underproduction with positive externalities.

- Regulation can help (Regulation kann Abhilfe schaffen).
---
Each user can enjoy a private gain from additional use while sharing the cost with everyone.

= 33 | Example: driving on the right | Rechtsfahrgebot
- The rule to drive on the right (Rechtsfahrgebot) is a coordination mechanism (Koordinationsmechanismus).
- It raises efficiency in road traffic.
---
A common rule makes the actions of approaching drivers predictable.

= 34 | Example: OPEC | Beispiel: OPEC
- Organization of the Petroleum Exporting Countries.
- It sets oil production quantities (Ölfördermengen) so that the price does not collapse.
---
Coordinating output addresses the incentive to produce too much in the earlier oil example.

= 35 | Example: fishing quotas | Beispiel: Fischereiquoten
- The EU Commission and the Council of the EU set catch quotas (Fangquoten) for fish every two years, in cooperation with neighbouring states.
- They are divided between countries.
- Compliance is checked and reported.
---
A common limit restricts the total catch. Dividing the quota makes each participant's share explicit.

= 36 | Example: CO2 certificates | Beispiel: CO2-Zertifikate
- EU companies need CO2 certificates (CO2-Zertifikate) to be allowed to produce CO2.
- Certificates can be traded, also by private persons.
- The supply of certificates is fixed. The price is determined by demand.
- That is, by a company's willingness to pay to produce CO2, and a person's willingness to pay to prevent CO2 production.
---
A firm may pay to emit. A private buyer may pay to keep a permit from being used. Both affect demand.
''');

final vwl5Figures = <String, Figure>{
  '5.2:x0': grid(r'Waiting for a friend.', [[r'Friend outside', r'Wait'], [r'Friend inside', r'Go in']], row: 34, size: 11.5),
  '5.3:x0': grid(r'Study group preparation.', [[r'Prepare', r'Material for discussion'], [r'All rely on others', r'No preparation']], row: 34, size: 11.5),
  '5.5:x0': grid(r'Business coordination.', [[r'Technology', r'Common standard'], [r'Launch', r'Date choice']], row: 34, size: 11.5),
  '5.10:x0': grid(r'Oil payoff matrix.', [[r'High, high', r'2 and 2'], [r'High, low', r'4 and 1'], [r'Low, high', r'1 and 4'], [r'Low, low', r'3 and 3']], row: 34, size: 11.5),
  '5.15:x0': grid(r'Equilibrium and efficiency.', [[r'Both low', r'3 each'], [r'Both high', r'2 each']], row: 34, size: 11.5),
  '5.17:x0': grid(r'The police offer.', [[r'Both deny', r'Tickets'], [r'One confesses', r'Unequal sentences'], [r'Both confess', r'Both in prison']], row: 34, size: 11.5),
  '5.18:x0': grid(r'Prisoner outcomes.', [[r'Deny together', r'Tickets'], [r'Confess alone', r'Go free'], [r'Confess together', r'Prison']], row: 34, size: 11.5),
  '5.23:x0': grid(r'Prisoner incentives.', [[r'Best responses', r'Both confess'], [r'Better for both', r'Both deny']], row: 34, size: 11.5),
  '5.24:x0': grid(r'Meeting place.', [[r'Venue A', r'Pub'], [r'Venue B', r'Opera']], row: 34, size: 11.5),
  '5.25:x0': grid(r'Different favourite venues.', [[r'Alex', r'Pub'], [r'Chris', r'Opera'], [r'Both', r'Meet']], row: 34, size: 11.5),
  '5.27:x0': grid(r'Failed coordination.', [[r'Same place', r'Meet'], [r'Different places', r'Miss']], row: 34, size: 11.5),
  '5.28:x0': grid(r'Route choice.', [[r'X', r'Longer route'], [r'Y', r'Congestion risk']], row: 34, size: 11.5),
  '5.30:x0': grid(r'Public goods.', [[r'Exclusion', r'No'], [r'Rivalry', r'No']], row: 34, size: 11.5),
  '5.31:x0': grid(r'Shared incentives.', [[r'Road', r'Use'], [r'Protection', r'Contribution']], row: 34, size: 11.5),
  '5.32:x0': grid(r'Unregulated outcomes.', [[r'Common resources', r'Overuse'], [r'Public goods', r'Underinvestment']], row: 34, size: 11.5),
};

const vwl5Questions = r'''
# 5.2
? Why might you wait instead of going into the lecture hall alone?
+ Your friend might also be late
- The lecture has been cancelled
- You agreed to meet inside
- Your friend called from inside
! The best choice depends on what your friend does.

# 5.2
? What is the risk of going in at once?
+ Sitting there alone
- Missing the exam
- Paying a fine
- Losing the seat
! Oder gehen Sie allein in die Vorlesung und sitzen dort allein?

# 5.3
? What is the alternative to bringing prepared solutions to the study group?
+ Coming unprepared to discuss approaches
- Submitting a joint exam
- Cancelling the homework
- Voting on members
! The right choice depends on what the others do.

# 5.3
? What is the purpose of the study group?
+ Discussing the homework
- Choosing a film
- Buying a dishwasher
- Planning a trip
! Um die Hausaufgaben zu besprechen.

# 5.4
? Which decision is open for the Netflix evening?
+ What to bring
- Whether to prepare homework
- Which road to take
- Which quota to set
! Was bringen Sie mit?

# 5.4
? Why is this a coordination problem?
+ The best choice depends on what the other brings
- Films are expensive
- Only one person may come
- The state decides
! Both could bring the same thing.

# 5.5
? Which example is given for a common technology standard?
+ USB-C
- An oil quota
- A speed limit
- A fishing licence
! Koordination auf gemeinsamen Standard?

# 5.5
? What may happen to the costs of environmental measures if others do not take part?
+ They are higher
- They disappear
- They are shared equally
- They are paid by OPEC
! The slide asks: höhere Kosten, wenn andere nicht mitmachen?

# 5.5
? For which decision do companies ask about competition and complements?
+ Release dates
- Fishing quotas
- Prison terms
- Driving rules
! Release dates for films, software and devices.

# 5.6
? What makes a decision a coordination problem?
+ Its success depends on the behaviour of others
- Its result is always the same
- It has no consequences
- Nobody can choose
! Erfolg eigener Aktion hängt vom Verhalten anderer ab.

# 5.6
? Which idea of Adam Smith does the lecture question?
+ Individual optimisation leads to the social optimum
- Goods are scarce
- Prices are fixed
- Trade is harmful
! The slide adds: oder nicht?

# 5.7
? What can a single small market participant change in the classical model?
+ Nothing on the market
- The market price
- All firms' costs
- Total demand
! Individuelles Verhalten kann Marktgeschehen nicht beeinflussen.

# 5.7
? What does the main theorem of welfare economics say?
+ If all optimise individually, the social optimum is reached
- The state must plan everything
- Large firms are efficient
- Quotas are needed
! It assumes small market participants.

# 5.8
? When does individual optimisation no longer lead to the social optimum?
+ When one participant influences the market
- When all are small
- When goods are homogeneous
- When prices are visible
! Beispiel: große Firmen.

# 5.8
? What would be possible although an equilibrium is reached?
+ Coordination on a better level
- A lower level only
- No change at all
- A negative price
! Koordination auf ein besseres Niveau wäre möglich.

# 5.9
? What can a reduction of oil production do?
+ Raise the price so much that profit rises
- Always lower the price
- Remove demand
- Fix the profit at zero
! Ölverknappung könnte Preis und Gewinn erhöhen.

# 5.9
? Through what does one country's profit depend on the other country?
+ The market price
- The exchange of workers
- A common budget
- The weather
! Both produce enough to influence the price.

# 5.10
? What are the payoffs when both countries produce large quantities?
+ (2, 2)
- (3, 3)
- (4, 1)
- (1, 4)
! The price is much lower, which reduces profit.

# 5.10
? What are the payoffs if only Saudi Arabia produces a lot, with its payoff first?
+ (4, 1)
- (1, 4)
- (2, 2)
- (3, 3)
! It sells a large quantity at a middle price.

# 5.10
? Which payoffs result when both countries restrict production?
+ (3, 3)
- (2, 2)
- (4, 1)
- (1, 4)
! Price and profit are then high.

# 5.15
? Which output is individually best for each country?
+ High output, whatever the other does
- Low output, whatever the other does
- No output
- The same as last year
! Because 2 > 1 and 4 > 3.

# 5.15
? Why is the equilibrium of the oil example not efficient?
+ Both would gain with low output
- Both have zero profit
- Only one country can produce
- Demand is missing
! (3, 3) is better for both than (2, 2).

# 5.16
? What are externalities on this slide?
+ One participant's behaviour influences others' profit
- Taxes on imports
- Prices outside the EU
- Costs of advertising
! Grund für Ineffizienzen sind Externalitäten.

# 5.16
? What does game theory (Spieltheorie) study?
+ Interactive decisions
- Sports results
- Independent decisions
- Past prices only
! Mikroökonomik mit „interaktiven“ Entscheidungen.

# 5.16
? What are rational market participants not interested in?
+ How their behaviour influences others
- Their own profit
- The market price
- Their own costs
! Therefore they ignore externalities.

# 5.17
? What happens if neither Alex nor Bob confesses?
+ They only get a ticket for speeding
- Both go to prison for a few years
- One goes free
- Both are locked up for very long
! Ohne Geständnis gibt es lediglich einen Strafzettel.

# 5.17
? What happens if A confesses and B does not?
+ A goes free, B is locked up for very long
- B goes free, A is locked up
- Both go free
- Both get a ticket
! Umgekehrt genauso.

# 5.18
? What are the payoffs for Alex and Bob, in that order, if only Bob confesses?
+ (−10, 0)
- (0, −10)
- (−5, −5)
- (−1, −1)
! Alex goes to prison for a long time and Bob goes free.

# 5.18
? Which payoffs result when both prisoners confess?
+ (−5, −5)
- (−1, −1)
- (0, −10)
- (−10, 0)
! Both go to prison for a few years.

# 5.18
? Which payoffs result when both prisoners deny?
+ (−1, −1)
- (−5, −5)
- (0, −10)
- (−10, 0)
! There is only the ticket for speeding.

# 5.23
? Which action is optimal for each prisoner, whatever the other does?
+ To confess
- To deny
- To wait
- To flee
! −5 is better than −10, and 0 is better than −1.

# 5.23
? Which result would be better for both prisoners than the equilibrium?
+ Both deny
- Both confess
- Only Alex confesses
- Only Bob confesses
! (−1, −1) instead of (−5, −5).

# 5.24
? What matters most to Alex and Chris?
+ Meeting at all
- Going to the pub
- Going to the opera
- Saving money
! Beiden ist es am wichtigsten, sich überhaupt zu treffen.

# 5.24
? Who prefers the opera?
+ Chris
- Alex
- Both
- Neither
! Alex prefers the Stammkneipe.

# 5.25
? What do Alex and Chris receive, in that order, if both go to the opera?
+ (3, 4)
- (4, 3)
- (1, 1)
- (0, 0)
! Both are happy, Chris a little more.

# 5.25
? What are the payoffs if Alex goes to the pub and Chris to the opera?
+ (1, 1)
- (0, 0)
- (3, 4)
- (4, 3)
! They do not meet, but each is in the preferred place.

# 5.25
? What are the payoffs if Alex goes to the opera and Chris to the pub?
+ (0, 0)
- (1, 1)
- (4, 3)
- (3, 4)
! They do not meet, and neither is in the preferred place.

# 5.27
? What determines the best place for Alex?
+ Where Chris goes
- The oil price
- The time of day
- The number of roads
! Optimales Verhalten hängt von anderer Person ab.

# 5.27
? What is failed coordination (Fehlkoordination) in this example?
+ They go to different places
- Both go to the pub
- Both go to the opera
- Both stay in touch
! Then the payoffs are only (1, 1) or (0, 0).

# 5.28
? What is the disadvantage of route Y?
+ Traffic jams when too many people use it
- A long detour
- It is closed
- It does not reach Berlin
! It is direct and therefore faster if few people use it.

# 5.28
? What is true of route X?
+ It is well built but makes a small detour
- It is the most direct route
- It is always blocked
- It is only for lorries
! Sehr gut ausgebaut, aber ein kleiner Umweg.

# 5.29
? Which two properties do common resources have?
+ No excludability, but rivalry
- Excludability and rivalry
- Excludability, no rivalry
- Neither excludability nor rivalry
! Nobody is excluded, but usability is limited.

# 5.29
? To what can common resources lead?
+ Overuse
- Underuse
- A monopoly
- Lower demand
! Das kann zu Übernutzung führen.

# 5.29
? Which resource is an example like the roads?
+ International fishing grounds
- Flood protection
- National defence
- Pay TV
! Clean air, clean water and the Allmende are also listed.

# 5.30
? How do public goods differ from common resources?
+ They have no rivalry
- They can exclude people
- They are always private
- They are always scarce
! Nutzung durch einen hat keinen Effekt auf Nutzbarkeit durch andere.

# 5.30
? Which public good is named on the slide with national defence?
+ Flood protection
- Fishing grounds
- Roads
- Oil
! Hochwasserschutz und Landesverteidigung.

# 5.30
? Which problem arises with public goods here?
+ Free riders
- Voting cycles
- High rents
- Lost patents
! Problem: Free Rider!

# 5.31
? What differs with common resources and public goods?
+ Individually and socially optimal decisions
- Supply and stock
- Price and tax
- Income and wealth
! They fall apart in both cases.

# 5.31
? What is the task of economists here?
+ Working out ways to restore efficiency
- Raising prices
- Abolishing all goods
- Counting free riders
! Erarbeiten von Wegen, Effizienz wiederherzustellen.

# 5.32
? What do negative externalities lead to without regulation?
+ Overproduction
- Underproduction
- The social optimum
- No production
! Positive externalities lead to underproduction instead.

# 5.32
? In which areas can there be too little investment?
+ Education, defence, infrastructure
- Oil, fish, traffic
- Films, software, devices
- Banks and shares
! Unterinvestition in Bildung, Verteidigung, Infrastruktur.

# 5.33
? What is the rule to drive on the right?
+ A coordination mechanism
- A tax
- An externality
- A public auction
! Rechtsfahrgebot ist ein Koordinationsmechanismus.

# 5.33
? What does the rule raise in road traffic?
+ Efficiency
- The number of cars
- Fuel prices
- Overuse
! Steigert Effizienz im Straßenverkehr.

# 5.34
? What does OPEC set?
+ Oil production quantities
- Fishing quotas
- Speed limits
- CO2 certificates
! Bestimmung von Ölfördermengen.

# 5.34
? Why does OPEC coordinate production?
+ So that the price does not collapse
- So that oil is free
- To raise demand for cars
- To protect fish
! Um den Preis nicht verfallen zu lassen.

# 5.35
? How often are the EU catch quotas set?
+ Every two years
- Every month
- Every ten years
- Only once
! Alle zwei Jahre, with neighbouring states.

# 5.35
? What happens with compliance with the quotas?
+ It is checked and reported
- It is voluntary
- It is ignored
- It is decided by lot
! Einhaltung wird geprüft und berichtet.

# 5.36
? What is fixed on the market for CO2 certificates?
+ The supply
- The price
- The demand
- The number of buyers
! The price is determined by demand.

# 5.36
? Who can trade CO2 certificates?
+ Companies and also private persons
- Only the EU Commission
- Only OPEC
- Only power stations
! Zertifikate können gehandelt werden, auch von Privatpersonen.

# 5.36
? Why might a private person buy a certificate?
+ To prevent CO2 production
- To produce more CO2
- To lower a tax
- To catch fish
! This willingness to pay is part of the demand.
''';

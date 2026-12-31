import '../figure.dart';
import '../figure_kinds.dart';
import '../script.dart';

final vwl1 = lecture(1, r'Economic choices', r'''
= 5 | What is economics? | Was ist Volkswirtschaftslehre?
- Economics (Volkswirtschaftslehre) is the “study of scarcity” (Lehre von der Knappheit).
- Scarcity of resources (Knappheit der Ressourcen) → how can as many needs as possible be met with the limited resources available?

Three basic questions:
- What is produced?
- How is it produced?
- For whom is it produced?
---
One field can grow different crops. Choosing a crop, a farming method and who receives the harvest answers three different questions.

= 6 | Three levels of economics | Was ist Volkswirtschaftslehre?
To analyse these questions, economics looks at three levels.

Microeconomics (Mikroökonomik):
- 1. Individual decisions, for example of households, producers, traders, …
- 2. Effects of the interaction of different agents or decision makers, above all on markets.

Macroeconomics (Makroökonomik):
- 3. Analysis of the economy as a whole.

- What effects do state interventions (legal framework, economic policy measures) have on single markets and on the whole economy?
---
A household's spending is one decision. Sales across a market reflect many decisions. National output covers the whole economy.

= 7 | Individual decisions | 1. Individuelle Entscheidungen
Households (Haushalte):
- How much to save, how much to consume, to invest?
- Which product to buy, what quantity, from which supplier?
- How much to work, which job to accept? …

Producers (Produzenten):
- Which product to offer, how much, at what price?
- Which production technology, which suppliers, how many workers, how many machines (how much AI)?
- Which jobs to advertise, which wages? …

- Also traders (Händler), banks (Banken), …
---
One person's choice of job meets a firm's choice of how much to offer.

= 8 | Interaction on markets | 2. Interaktion auf Märkten
Goods markets (Gütermärkte):
- Which products, which quantities, how high are the prices?
- How high are the profits of the companies? How high is consumer surplus (Konsumentenrente), and what do we mean by it? How high is welfare (Wohlfahrt)?
- What role does market regulation (Marktregulierung) play?

Financial markets (Finanzmärkte):
- How do prices develop?
- How stable or volatile is the price development?
- What role do expectations (Erwartungen) play, and how are they formed?

- Also labour markets (Arbeitsmärkte), credit markets (Kreditmärkte), …
---
To study a market, connect the decisions on both sides. A sale requires both an offer and a buyer.

= 9 | Macroeconomic analysis | 3. Makroökonomische Analyse
- How high is gross domestic product (Bruttoinlandsprodukt, and what exactly is the BIP)?
- What causes economic growth (Wirtschaftswachstum)?
- What causes business cycle fluctuations (Konjunkturschwankungen)?
- How are income and wealth distributed?
- How high is unemployment (Arbeitslosigkeit)?
- How do foreign trade surpluses and deficits (Außenhandelsüberschüsse, -defizite) arise?
- What effects does inflation have?
- Which level of public debt (Staatsschulden) is sustainable in the long run?
- …
---
The question changes from what one firm produces to what the entire economy produces.

= 10 | The world is very complicated | Die Welt ist sehr kompliziert …
- An economy (or even just a single market) is a very complex system. It is influenced by the interaction of many individual decision makers.

Many economic decisions must be made under great uncertainty (Unsicherheit) about:
- the overall economic and political conditions,
- technological developments,
- the behaviour of other market participants, …

- → Expectations (Erwartungen) play a big role.
- → The analysis of economic questions is often very challenging.
---
A producer chooses capacity today based on what it expects buyers and competitors to do later.

= 11 | Interaction and expectations | Interaktion und Erwartungen
- Even under very simple conditions, it can be very hard to make good decisions when the result also depends on the decisions of others.

A simple experiment shows this:
- Everyone names a number between 0 and 100.
- The average (Mittelwert) of all numbers is calculated.
- The winner is the person whose number is closest to 2/3 of this average.
- Which number should you choose?

Analogy to the financial market (Finanzmarkt):
- Whether a share price rises or falls depends on how many other market participants buy or sell the share.
- → What matters is to predict what the other market participants think of the share.
---
If the average turns out to be 45, the target is 30. Your best guess depends on what you expect everyone else to choose.

= 12 | Individual rationality and the overall result | Individuelle Rationalität und Gesamtwirtschaftliches Ergebnis
- Adam Smith (1776), “The Wealth of Nations” (Der Wohlstand der Nationen): we do not get our food because the butcher, brewer and baker are kind, but because they follow their own interests.
- Classic question of economics: is it best for the whole economy when everyone acts in the way that is best from their own point of view?

Sometimes this is so, but often it is not:
- Football stadium: one person stands up to see better → everyone around stands up → all stand and see just as well as before.
- Overfishing (Überfischung): if all fishers choose the catch that is best from their own point of view, the pond is emptied too fast → not optimal for the whole economy.

- → State interventions (regulation, taxes, …) can lead to improvements, but can also cause distortions (Verzerrungen) → what do optimal state interventions look like?
---
One spectator sees better by standing. When everyone stands the advantage disappears. The same choice looks different from the group's perspective.

= 13 | Current questions of economics | Volkswirtschaftlicher Bezug
Many urgent current questions are related to economics:
- What effect will the spread of AI applications have on employment and wages?
- Do digital platforms need stronger regulation?
- How can economic growth in Germany be promoted?
- What effects do new tariffs (Zölle) have on world trade and on companies and consumers in Germany?
- How strongly should the state intervene in the housing market (Wohnungsmarkt)?
- Should the date of the EU “ban on combustion engines” (Verbrennerverbot) be postponed?
---
The slide poses questions. To answer one, identify who changes behaviour and which outcome should be measured.

= 14 | Methods | Methoden
Different methods can be used to study economic questions:
- (Statistical) analysis of empirical data (Analyse empirischer Daten).
- Surveys, case studies (Befragungen, Fallstudien).
- Experiments: laboratory and field experiments (Labor- und Feldexperimente).
- Theoretical models (theoretische Modelle).
- Simulation models (Simulationsmodelle).
- …

- This lecture does not focus on methods, but on the discussion of different economic questions.
---
A survey asks people what they do. An experiment changes conditions to observe responses. A model describes how choices fit together.
''');

final vwl1Figures = <String, Figure>{
  '1.5:x0': grid(r'Scarcity.', [[r'What?', r'Product'], [r'How?', r'Method'], [r'For whom?', r'Recipients']], row: 34, size: 11.5),
  '1.7:x0': grid(r'Individual choices.', [[r'Household', r'Job choice'], [r'Producer', r'Wage offer']], row: 34, size: 11.5),
  '1.8:x0': grid(r'Market interaction.', [[r'Goods', r'Prices and sales'], [r'Finance', r'Price fluctuations']], row: 34, size: 11.5),
  '1.9:x0': grid(r'Macroeconomic analysis.', [[r'Output', r'GDP'], [r'Jobs', r'Unemployment'], [r'Prices', r'Inflation']], row: 34, size: 11.5),
  '1.13:x0': grid(r'Economic policy questions.', [[r'AI', r'Jobs and wages'], [r'Tariffs', r'World trade'], [r'Regulation', r'Platforms']], row: 34, size: 11.5),
  '1.14:x0': grid(r'Research methods.', [[r'Survey', r'Ask'], [r'Experiment', r'Observe responses'], [r'Simulation', r'Run a model']], row: 34, size: 11.5),
};

const vwl1Questions = r'''
# 1.5
? Which problem is at the centre of economics?
+ Scarcity of resources
- Unlimited resources
- The absence of needs
- Identical preferences
! Economics is the „Lehre von der Knappheit“, the study of scarcity.

# 1.5
? Which basic question concerns recipients?
+ For whom is production intended?
- How is production organised?
- What is produced?
- How much is saved?
! The three basic questions are what, how and for whom.

# 1.5
? Which question concerns the production method?
+ How is it produced?
- For whom is it produced?
- What is produced?
- Who receives the output?
! „How is it produced?“ comes between what is produced and for whom.

# 1.6
? Which field examines the economy as a whole?
+ Macroeconomics
- Microeconomics
- Household choice alone
- Individual price decisions
! Makroökonomik is the analysis of the economy as a whole.

# 1.6
? Which field covers individual decisions and market interactions?
+ Microeconomics
- Macroeconomics alone
- Research methods
- Statistical analysis alone
! Mikroökonomik covers the first two levels: individual decisions and their interaction on markets.

# 1.6
? What can government intervention affect according to the lecture?
+ Both individual markets and the economy as a whole
- Only individual sellers
- Only banks
- Only households
! The slide asks about effects on single markets and on the whole economy.

# 1.7
? Which decision is assigned to households?
+ How much to save and consume
- Which production technology to install
- Which suppliers to use for production
- How many workers to hire
! Households also decide what to buy, how much to work and which job to accept.

# 1.7
? Which choice is assigned to producers?
+ What wage to offer
- Which job to accept
- How much household income to save
- Which product to buy for personal use
! Producers also decide about products, prices, technology, suppliers and workers.

# 1.7
? Which other decision makers are named alongside households and producers?
+ Traders and banks
- Only households
- Only employees
- Only consumers
! The slide adds Händler and Banken.

# 1.8
? Which question belongs to financial markets?
+ How volatile are prices?
- How many workers does a firm hire?
- How much should a household save?
- What technology should a producer install?
! Wie stabil oder volatil ist die Preisentwicklung?

# 1.8
? Which measure is mentioned alongside profits in the goods market?
+ Consumer surplus
- National debt
- Trade balance
- Unemployment rate
! The slide asks for company profits, Konsumentenrente and Wohlfahrt.

# 1.8
? Which two further markets are listed after goods and financial markets?
+ Labour and credit
- Labour and elections
- Credit and elections
- Elections and employment
! Auch Arbeitsmärkte, Kreditmärkte, …

# 1.9
? Which measure of total output appears in macroeconomic analysis?
+ GDP
- One company’s sales
- A shop’s price
- One household’s savings
! GDP is the Bruttoinlandsprodukt (BIP).

# 1.9
? Which economy-wide labour indicator is listed?
+ Unemployment rate
- One applicant’s offer
- A firm’s staffing decision
- An individual’s job choice
! Wie hoch ist die Arbeitslosigkeit?

# 1.9
? Which public finance question is raised in the macroeconomic list?
+ What level of public debt is sustainable?
- Which job should I take?
- Which supplier should a firm select?
- What product should a firm make?
! The slide asks which level of Staatsschulden is sustainable in the long run.

# 1.10
? Why are economic decisions difficult to analyse?
+ Many individual decisions interact
- All future conditions are known
- Only one decision matters
- Technology never changes
! An economy is influenced by the interaction of many individual decision makers.

# 1.10
? What is uncertain alongside political and economic conditions and technology?
+ Behaviour of other market participants
- The rules of the number game
- The definition of GDP
- The number of fields of economics
! Uncertainty covers conditions, technology and the behaviour of other market participants.

# 1.10
? What becomes especially important under uncertainty?
+ Expectations
- A ban on saving
- Identical decisions
- Fixed future prices
! Erwartungen play a big role because decisions are made under great uncertainty.

# 1.11
? Which numbers can participants submit in the classroom game?
+ 0 to 100
- 0 to 10
- 1 to 50
- 100 to 200
! Everyone names a number between 0 and 100.

# 1.11
? Which target determines the winner of the number game?
+ Two thirds of the mean
- Half the largest entry
- The smallest entry
- The largest entry
! The winner is closest to 2/3 of the average of all numbers.

# 1.11
? Which market illustrates anticipating the expectations of others?
+ Financial market
- Labour market
- Housing market
- Credit market only
! A share price depends on what other market participants think of the share.

# 1.12
? Which environmental example illustrates a poor collective outcome?
+ Overfishing
- A laboratory survey
- A price quotation
- An engine regulation date
! If each fisher chooses the best catch from their own point of view, the pond is emptied too fast.

# 1.12
? What is the possible effect of taxes and regulation?
+ Improvement or distortion
- Improvement in every case
- Distortion in every case
- No effect in any case
! State interventions can lead to improvements but can also cause Verzerrungen.

# 1.12
? What happens in the stadium example when others follow the first spectator?
+ Everyone stands without a better view
- Only one spectator stands
- The seats increase in number
- Nobody can stand
! All stand and see just as well as before.

# 1.13
? Which employment question is raised about AI?
+ Its effect on employment and wages
- Its effect on the rules of the number game
- How to calculate a survey mean
- How to choose a lottery winner
! The slide asks how the spread of AI affects Beschäftigung and Löhne.

# 1.13
? Which policy is discussed in relation to world trade?
+ Tariffs
- Stadium seating
- A household’s job choice
- An individual savings decision
! The slide asks about the effects of new Zölle on world trade, companies and consumers.

# 1.13
? Which market is mentioned in a question about government intervention?
+ Housing
- Used books
- Sports tickets
- Art
! Wie stark sollte der Staat in den Wohnungsmarkt eingreifen?

# 1.14
? Which two settings are named for experiments?
+ Laboratory and field
- Home and school
- Town and country
- Bank and factory
! Labor- und Feldexperimente.

# 1.14
? Which method asks people questions directly?
+ Survey
- Simulation
- Theoretical model
- Statistical analysis of existing data
! Befragungen are listed together with Fallstudien.

# 1.14
? Which two types of models appear in the research methods list?
+ Theoretical and simulation models
- Only mathematical forecasts
- Only surveys and interviews
- Only historical descriptions
! The slide lists theoretische Modelle and Simulationsmodelle.
''';

import '../figure.dart';
import '../figure_kinds.dart';
import '../script.dart';

final vwl6 = lecture(6, r'Insurance', r'''
= 3 | What are risks? | Was sind Risiken?
Intuition:
- Risk (Risiko) is the possibility that an event or an action leads to a negative result.
- Two things are considered: the probability that it happens (Eintrittswahrscheinlichkeit) and the size of the damage (Schadensausmaß).

Examples:
- Illness (Krankheit).
- Fire (Feuer).
- Car accident (Autounfall).
- Stock market crash (Börsencrash).
---
A rare large loss and a frequent small one differ in both dimensions. Check frequency and severity separately.

= 4 | Risk in an economic model | Ökonomische Modellierung
Economists model risks in a somewhat more abstract way:
- There are different states of the world (Zustände der Welt): “I am ill” or “I am healthy”.
- In every state there are (possibly negative) payoffs (Auszahlungen) for the decision maker.
- Different states can lead to different payoffs.
- If there is more than one possible payoff, the decision maker faces a risk.
---
List what the person receives in each state. If every amount is identical there is no payoff uncertainty.

= 5 | Risk as a lottery | Risiko als Lotterie
- If she knows the probability distribution over the states, she also knows the probability distribution (Wahrscheinlichkeitsverteilung) over the payoffs.
- Risk is shown as a lottery (Lotterie): different (positive or negative) payoffs occur with certain probabilities.

Example:
- With probability 0.8 you receive €4,000.
- With probability 0.2 you receive €0.
---
Weight each outcome by its probability. Here the expected amount is €3,200 even though that amount is never paid directly.

= 6 | Payoffs in a chart | Graphische Darstellung
- The payoff depends on the state of the world.
- Horizontal axis: payoff in state 1. Vertical axis: payoff in state 2.
- The point shows a high payoff (hohe Auszahlung) in state 1 and a low payoff (niedrige Auszahlung) in state 2.
---
One point records two possible outcomes. Read across and up to recover them.

= 7 | Preferences over lotteries | Präferenzen über Lotterien
- Microeconomics starts with individual preferences (Präferenzen): over objects, but also over lotteries.

Which lottery do you prefer?

| Lottery | Probability | You receive |
| A | 0.8 | €4,000 |
| A | 0.2 | €0 |
| B | 1 | €3,000 |

- Source: “Prospect Theory” by Daniel Kahneman and Amos Tversky.
---
The risky choice has €200 more expected money. Someone may still prefer the certain payment because it removes the risk of receiving nothing.

= 8 | Experiment: a lottery | Experiment
We play the following game:
- €1 lies on the table.
- You throw a coin.
- Heads (Kopf): you take all the money on the table.
- Tails (Zahl): the money is doubled and you may throw again.
- The game ends as soon as you throw heads.
- How much would you be willing to pay to play?
---
Two tails raise the pot from €1 to €4. A head on the next throw ends the game at €4.

= 9 | St Petersburg paradox | St. Petersburg-Paradox
| Result (K heads, Z tails) | Payoff | Probability |
| K | €1 | 1/2 |
| ZK | €2 | 1/4 |
| ZZK | €4 | 1/8 |
| ZZZK | €8 | 1/16 |

Expected payoff (erwartete Auszahlung):

$$! \frac{1}{2} \cdot 1 + \frac{1}{4} \cdot 2 + \frac{1}{8} \cdot 4 + \frac{1}{16} \cdot 8 + ... $$
$$! = \frac{1}{2} + \frac{1}{2} + \frac{1}{2} + \frac{1}{2} + ... = \infty $$

---
The prize doubles as its probability halves. Every additional term adds the same positive amount, so the sum has no finite limit.

= 10 | Risk aversion | Risikoaversion: konkave Nutzenfunktionen
- Risk aversion (Risikoaversion) is shown by a concave utility function (konkave Nutzenfunktion). Horizontal axis: money. Vertical axis: utility.
- The lottery pays a low amount with p = 0.5 and a high amount with p = 0.5.
- On the money axis: low payoff, certain payoff that gives the same utility as the lottery, expected payoff of the lottery, high payoff.
- On the utility axis: low utility, expected utility of the lottery (erwarteter Nutzen), high utility.
- The distance between the expected payoff and that certain payoff is the maximum willingness to pay to get rid of the risk.
- Risk-averse individuals are willing to pay money so that the risk is taken away from them.
---
Take the midpoint of the two utility heights. The sure money giving this height lies below the expected amount.

= 11 | What are insurances? | Was sind Versicherungen?
- An insurance (Versicherung) is a contractual system that protects against financial risks. If an insured event happens, the person affected receives a payment from the insurer.

| Event | What the insurance pays |
| Illness | Costs of medical care |
| Fire | Costs of renovation or a new building |
| Car accident | Costs of medical care and/or damage |
| Stock market crash | Payout of derivatives on falling prices (e.g. put options) |

---
Identify the event first, then the financial loss the contract is designed to offset.

= 12 | Insurance as a lottery | Versicherungen im ökonomischen Modell
Insurance in the economic model:
- The payoff depends on the state of the world.
- So insurance is also a lottery.
- But its payoffs should balance the original risk (ursprüngliches Risiko ausgleichen).

So:
- high payoffs in the state of the world with high damage,
- no payoff in the state of the world without damage.
---
The contract is risky by itself. Combined with the original risk, it moves money into the state where it is most needed.

= 13 | Full and partial cover | Vollständige und teilweise Absicherung
With insurance, payoffs should depend less on the state of the world (or not at all):
- Health insurance (Krankenversicherung): costs of visits to the doctor are covered completely. Illness causes no costs.
- Fully comprehensive car insurance (Vollkasko): damage is compensated. The driver's payoff is always the same, accident or not.

Risk can also be covered partly (teilweise):
- Vollkasko with a deductible (Selbstbeteiligung): the damage is reduced significantly (at most the deductible), but a residual risk (Restrisiko) remains.
---
If a policy covers losses above €200, the first €200 remain with the person. Some risk stays even after buying cover.

= 14 | Perfectly covered risk | Winkelhalbierende
- On the 45° line (Winkelhalbierende), the risk is covered perfectly, because the payoffs are the same in both states of the world.
- In state 1, a payment is made to the insurance. In state 2, the insurance pays out.
- Risk and insurance fit each other perfectly.
---
Moving left lowers the first payout. Moving up raises the second. A point on the diagonal has no remaining difference.

= 15 | Price of the insurance | Je teurer die Versicherung …
- The same chart: the insurance again leads from the point (high payoff, low payoff) to the 45° line.
- The more expensive the insurance, the closer the point is to the origin (Ursprung) …
---
At the intersection both coordinates agree. Check each axis to verify equal final payoffs.

= 16 | Not fully covered | Nicht vollständig abgesichert
- The same chart, but here the risk is not completely covered.
- The new point lies closer to the 45° line, but does not reach it.
---
A smaller gap means less risk. The remaining distance to the equal-payoff line shows why protection is incomplete.

= 17 | Why insurance? Individual view | Individuelle Sichtweise
- The standard of living (Lebensstandard) is protected against exorbitant damage.
- Finances can be planned better, because payoffs do not depend (or depend less) on the future state of the world.
- General dislike of risk (generelle Abneigung gegen Risiko) (?)
---
A known regular cost is easier to budget for than an unpredictable large repair.

= 18 | Why insurance? Social view | Soziale Sichtweise
- Individuals generally do not like risk.
- They are willing to accept a lower expected payoff if this reduces the risk.
- The other way round: if they could receive the same expected payoff without risk, they would be better off.
- That is the idea of an insurance company (Versicherungsunternehmen).
---
People can gain in utility by sharing uncertain losses even without creating additional money.

= 19 | Pareto improvement by insurance | Pareto-Verbesserung durch Versicherung
- The chart is a box. One corner is the zero point of the individual (0-Punkt Individuum), the opposite corner is the zero point of the insurance (0-Punkt Versicherung). The axes show the payoffs in state 1 and state 2.
- Iso-profit curve (Iso-Profit-Kurve) of an insurance.
- Indifference curve (Indifferenzkurve) of a risk-averse individual.
- Between the two curves lie possible Pareto improvements (mögliche Pareto-Verbesserungen).
---
A viable agreement must satisfy both sides. A contract attractive to only one side lies outside that shared region.

= 20 | Pooling risks | Risikopooling
The risk of many individuals can be “pooled”:
- All pay a contribution (Beitrag), independent of the state of the world.
- If someone suffers damage, it is compensated by the contributions.

- For each individual, the risk is replaced by a negative payoff that does not depend on the state of the world.
- This is worth it for the insured as long as this negative payoff is not much more negative than the expected loss (erwarteter Verlust).
---
One person's loss is financed by many small payments. Compare the contribution with the expected loss and the value of reduced risk.

= 21 | Insurance and efficiency | Effizienz
- So not only the individual standard of living is protected.
- If all are willing to pay for the protection, the utility of all rises too.
- Risk pooling therefore raises efficiency (Effizienz): some are made strictly better off without anyone being made worse off.
- From a welfare perspective (Wohlfahrtsperspektive), insurances are therefore desirable.
---
The social gain comes from shifting risk to a group that can bear it more easily.

= 22 | Different individual risks | Idiosynkratische Risiken
- Not all individuals have the same probability of damage (Schadenswahrscheinlichkeit).

| Insurance | Risk factors |
| Health (Krankenversicherung) | genetic predisposition, age, sex, occupation, income, prevention |
| Fire (Feuerversicherung) | age and quality of the wiring, heating, chimney, gas cooker, behaviour |
| Vehicle (Fahrzeugversicherung) | driving experience, driving behaviour, where the vehicle is kept, place |

- But insurance contributions are (often) independent of these risk factors.
---
Two people paying the same amount can bring different expected losses into the pool.

= 23 | Market for voluntary insurance | Freiwillige Versicherungen
- Individuals decide whether to insure themselves.
- Insurance companies analyse the probabilities of damage of the insured.
- Insurance premiums (Versicherungsprämien) depend on the probabilities of damage.

In equilibrium (Gleichgewicht):
- Individuals insure themselves exactly when they want to.
- The insurance company makes no loss.
---
The premium affects who joins. Who joins affects the amount needed to cover claims.

= 24 | Who drops out first? | Die risikoärmsten Individuen
The chart orders the population from 0 to 1. Vertical axis: expected damage (erwarteter Schaden). It shows:
- the cumulative distribution of willingness to pay (Zahlungsbereitschaften),
- the cumulative distribution of expected damage (erwartete Schadenshöhen).

- The average damage of the whole population is the minimum price of the insurance (Mindestpreis).
- One part of the population would not insure itself voluntarily at this price.
- The individuals with the lowest risk do not insure themselves! This pushes up the average damage of the insured.
---
Remove those low expected claims and calculate the average among those left. It rises.

= 25 | The price rises further | Weitere risikoarme Individuen
- In the same chart, more low-risk individuals do not insure themselves.
- The average damage of the insured, and with it the price of the insurance, rises further.
---
The same selection step can repeat because the group changes after each price adjustment.

= 26 | The equilibrium | Im Gleichgewicht
- In equilibrium, only individuals with high risk are insured.
- Insurance prices are very high.
---
The remaining group differs from the original population. Its average loss is the relevant cost for the insurer.

= 27 | Adverse selection | Adverse Selektion
- With voluntary insurance there is a danger that large parts of the population stay uninsured (unversichert).
- Example: health insurance in the USA.
- This is undesirable both from an individual and from a social point of view.
- Therefore health insurance is compulsory in Germany (Krankenversicherungspflicht).
---
When low-risk people leave, private choices can undermine a broader pool that could have shared risk.
''');

final vwl6Figures = <String, Figure>{
  '6.16:s0': plot('Partial cover: the point does not reach the 45° line.', [path(const [(0, 0), (6.5, 6.5)], tint: Tint.teal, label: '45°', side: Side.above), path(const [(7, 1.5), (5.3, 3.2)], tint: Tint.orange, arrow: true), guide(7, 1.5, onX: 'high', onY: 'low'), dot(7, 1.5), dot(5.3, 3.2)], maxX: 9, maxY: 7, x: 'State 1', y: 'State 2'),
  '6.14:s0': plot('Insurance moves the point to the 45° line.', [path(const [(0, 0), (6.5, 6.5)], tint: Tint.teal, label: '45°', side: Side.above), path(const [(7, 1.5), (4.2, 4.2)], tint: Tint.orange, arrow: true), guide(7, 1.5, onX: 'high', onY: 'low'), dot(7, 1.5), dot(4.2, 4.2)], maxX: 9, maxY: 7, x: 'State 1', y: 'State 2'),
  '6.10:s1': plot('Concave utility function. A certain payoff below the expected payoff gives the same utility as the lottery.', [path(const [(0, 0), (0.5, 2.12), (1, 3), (2, 4.24), (3, 5.2), (4, 6), (5, 6.71), (6, 7.35), (7, 7.94), (8, 8.49), (9, 9)], tint: Tint.blue), path(const [(1, 3), (9, 9)], tint: Tint.orange, dashed: true), guide(1, 3, onX: 'low'), guide(4, 6, onX: 'certain'), guide(5, 6), guide(9, 9, onX: 'high'), dot(4, 6), dot(5, 6)], maxX: 12, maxY: 10, x: 'Money', y: 'Utility'),
  '6.6:s1': plot('High payoff in state 1, low payoff in state 2.', [guide(7, 2, onX: 'high', onY: 'low'), dot(7, 2)], maxX: 9, maxY: 7, x: 'State 1', y: 'State 2'),
  '6.3:x0': grid(r'Risk.', [[r'Risk', r'Probability'], [r'Risk', r'Loss size']], row: 34, size: 11.5),
  '6.4:x0': grid(r'States of the world.', [[r'Healthy', r'One payoff'], [r'Ill', r'Another payoff']], row: 34, size: 11.5),
  '6.5:x0': grid(r'Lottery.', [[r'80%', r'€4,000'], [r'20%', r'€0']], row: 34, size: 11.5),
  '6.6:x0': grid(r'State diagram.', [[r'Horizontal', r'State 1'], [r'Vertical', r'State 2']], row: 34, size: 11.5),
  '6.7:x0': grid(r'Lottery preferences.', [[r'A', r'€3,200 expected'], [r'B', r'€3,000 certain']], row: 34, size: 11.5),
  '6.9:x0': grid(r'St Petersburg paradox.', [[r'1 × ½', r'0.5'], [r'2 × ¼', r'0.5'], [r'4 × ⅛', r'0.5']], row: 34, size: 11.5),
  '6.10:x0': grid(r'Risk aversion.', [[r'Certain mean', r'Higher utility'], [r'Risky pair', r'Lower mean utility']], row: 34, size: 11.5),
  '6.12:x0': grid(r'Insurance lottery.', [[r'High damage', r'High benefit'], [r'No damage', r'No claim']], row: 34, size: 11.5),
  '6.13:x0': grid(r'Full and partial protection.', [[r'Full cover', r'Loss offset'], [r'Deductible', r'Residual risk']], row: 34, size: 11.5),
  '6.16:x0': grid(r'Residual risk.', [[r'Before', r'Large gap'], [r'After', r'Smaller gap']], row: 34, size: 11.5),
  '6.19:x0': grid(r'Pareto improvement.', [[r'Individual', r'Acceptable utility'], [r'Insurer', r'No loss']], row: 34, size: 11.5),
};

const vwl6Questions = r'''
# 6.3
? Which two things does the idea of risk consider?
+ Probability and size of the damage
- Price and quantity
- Age and income
- Supply and demand
! Eintrittswahrscheinlichkeit und Schadensausmaß.

# 6.3
? Which risk from finance is on the slide?
+ Stock market crash
- Bank holiday
- Tax return
- Credit card
! The examples are illness, fire, car accident and Börsencrash.

# 6.4
? When does a decision maker face a risk in the model?
+ When more than one payoff is possible
- When the payoff is certain
- When there is only one state
- When payoffs are never negative
! Gibt es mehr als eine mögliche Auszahlung, she faces a risk.

# 6.4
? What are “I am ill” and “I am healthy” in the model?
+ States of the world
- Payoffs
- Lotteries
- Premiums
! Verschiedene Zustände der Welt.

# 6.5
? How is risk represented in the model?
+ As a lottery
- As a price
- As a contract
- As a tax
! Different payoffs occur with certain probabilities.

# 6.5
? What is the probability of receiving nothing in the example?
+ 0.2
- 0.8
- 0.5
- 1
! With probability 0.8 you receive €4,000 and with 0.2 you receive €0.

# 6.6
? What does the horizontal axis of the chart show?
+ Payoff in state 1
- Payoff in state 2
- Probability
- Insurance price
! Auszahlung in Zustand der Welt 1.

# 6.6
? In which state does the point have the low payoff?
+ State 2
- State 1
- Both states
- Neither state
! The point lies far to the right but low.

# 6.7
? What does lottery B pay?
+ €3,000 for certain
- €4,000 for certain
- €3,000 with probability 0.8
- €0 with probability 0.2
! Mit Wahrscheinlichkeit 1 erhalten Sie 3000.

# 6.7
? Where does the choice between the two lotteries come from?
+ Prospect Theory
- The Wealth of Nations
- A Theory of Justice
- Game theory of oil
! The authors are Daniel Kahneman and Amos Tversky.

# 6.8
? What happens after tails (Zahl)?
+ The money is doubled and you throw again
- You take the money
- The game ends
- You lose €1
! Bei Zahl verdopple ich das Geld.

# 6.8
? When does the game end?
+ As soon as you throw heads
- After four throws
- As soon as you throw tails
- When €8 is reached
! Das Spiel endet, sobald Sie Kopf geworfen haben.

# 6.9
? How large is the expected payoff of the coin game?
+ Infinitely large
- €1
- €8
- €0.50
! Every possible result adds another 1/2 to the sum.

# 6.9
? What is the payoff of the result ZZK?
+ €4
- €2
- €8
- €1
! The money is doubled twice, with a probability of 1/8.

# 6.9
? How much does each possible result add to the expected payoff?
+ 1/2
- 1
- 1/4
- 2
! For example 1/8 · 4 = 1/2.

# 6.10
? What shape does the utility function of a risk-averse person have?
+ Concave
- Straight
- Falling
- Vertical
! Risikoaversion: konkave Nutzenfunktionen.

# 6.10
? What are risk-averse individuals willing to do?
+ Pay money to have the risk taken away
- Pay money to receive more risk
- Ignore all risks
- Refuse every certain payoff
! They pay up to their maximum Zahlungsbereitschaft to get rid of the risk.

# 6.10
? How does the certain payoff with the same utility compare with the expected payoff?
+ It is lower
- It is higher
- It is equal
- It is always zero
! The difference is the maximum willingness to pay to avoid the risk.

# 6.11
? What protects against a stock market crash on the slide?
+ Derivatives such as put options
- Fire insurance
- Health insurance
- A new building
! Auszahlung von Derivaten auf fallende Kurse (z. B. Put Optionen).

# 6.11
? What does the insurance pay after a fire?
+ Costs of renovation or a new building
- Costs of medical care
- Falling share prices
- Nothing
! Erstattung der Kosten für Renovierung/Neubau.

# 6.12
? Why is insurance also a lottery in the model?
+ Its payoff depends on the state of the world
- It is sold in shops
- Its price is random
- It has only one payoff
! Auszahlung hängt vom Zustand der Welt ab.

# 6.12
? When does the insurance pay nothing?
+ In the state without damage
- In the state with high damage
- In every state
- Never
! Keine Auszahlung im Zustand der Welt ohne Schaden.

# 6.13
? What remains with a deductible (Selbstbeteiligung)?
+ A residual risk
- No risk at all
- The full damage
- A profit
! Die Schadenshöhe wird gesenkt, aber Restrisiko bleibt bestehen.

# 6.13
? What is the driver's payoff with full Vollkasko cover?
+ Always the same, accident or not
- Higher after an accident
- Zero without an accident
- Random
! Damage is compensated completely.

# 6.14
? What holds on the 45° line?
+ Payoffs are equal in both states
- The payoff is zero in state 1
- The insurance is free
- The risk is largest
! Das Risiko ist hier perfekt abgesichert.

# 6.14
? What happens in state 1 in the chart?
+ A payment is made to the insurance
- The insurance pays out
- The contract ends
- Nothing is paid
! Zahlung an die Versicherung in Zustand der Welt 1.

# 6.15
? Where does the insured point lie when the insurance is more expensive?
+ Closer to the origin
- Further from the origin
- Above the 45° line
- On the vertical axis
! Je teurer die Versicherung, desto näher am Ursprung.

# 6.15
? Which line does the insured point still reach in this chart?
+ The 45° line
- The horizontal axis
- The vertical axis
- The demand curve
! Payoffs are still equal in both states, only lower.

# 6.16
? How can you see in the chart that the risk is not completely covered?
+ The point does not reach the 45° line
- The point lies on the 45° line
- The point is the origin
- There is no point
! Payoffs still differ between the two states.

# 6.16
? In which state is the payoff still higher with partial cover here?
+ State 1
- State 2
- Both are equal
- Neither
! The point stays below the 45° line.

# 6.17
? Why can finances be planned better with insurance?
+ Payoffs depend less on the future state
- Income always rises
- Premiums are refunded
- Damage never happens
! Auszahlungen hängen nicht oder weniger vom zukünftigen Zustand ab.

# 6.17
? What is protected against exorbitant damage?
+ The standard of living
- The insurer's profit
- The share price
- The tax rate
! Lebensstandard wird abgesichert.

# 6.18
? What do individuals accept in order to reduce risk?
+ A lower expected payoff
- A higher risk
- A longer contract
- A higher damage
! Sie nehmen eine niedrigere erwartete Auszahlung in Kauf.

# 6.18
? When would individuals be better off, according to the slide?
+ With the same expected payoff without risk
- With the same payoff and more risk
- With no payoff
- With a random premium
! This is the idea of an insurance company.

# 6.19
? Where do the possible Pareto improvements lie?
+ Between the iso-profit curve and the indifference curve
- At the individual's zero point
- At the insurer's zero point
- Outside the box
! There one side gains without the other side losing.

# 6.19
? Whose curve is the iso-profit curve?
+ The insurance's
- The individual's
- The state's
- The doctor's
! The indifference curve belongs to the risk-averse individual.

# 6.20
? By what is damage compensated in a risk pool?
+ The contributions of all
- A state loan
- The person's savings only
- Falling prices
! Schäden werden durch die Beiträge kompensiert.

# 6.20
? What replaces the risk of each individual in the pool?
+ A fixed negative payoff
- A higher risk
- A lottery ticket
- A tax refund
! It does not depend on the state of the world.

# 6.20
? When is pooling worth it for the insured?
+ When the contribution is not much larger than the expected loss
- When nobody pays
- When all suffer damage
- When the loss is certain
! The fixed negative payoff must not be much more negative than the expected loss.

# 6.21
? Why does risk pooling raise efficiency?
+ Some gain without anyone losing
- All pay nothing
- Damage disappears
- The insurer always loses
! Manche werden strikt besser gestellt, and nobody is worse off.

# 6.21
? How are insurances judged from a welfare perspective?
+ Desirable
- Harmful
- Neutral
- Forbidden
! Aus Wohlfahrtsperspektive wünschenswert.

# 6.22
? Which risk factor belongs to fire insurance?
+ Quality of the wiring
- Driving experience
- Genetic predisposition
- Occupation
! The slide also lists heating, chimney, gas cooker and behaviour.

# 6.22
? How do contributions often relate to the risk factors?
+ They are independent of them
- They follow them exactly
- They fall with every risk
- They are set by the driver
! Versicherungsbeiträge sind häufig unabhängig von diesen Risikofaktoren.

# 6.23
? What holds for the insurance company in equilibrium?
+ It makes no loss
- It makes the largest loss
- It insures everyone
- It charges no premium
! Versicherungsunternehmen macht keinen Verlust.

# 6.23
? On what do premiums depend on this market?
+ Probabilities of damage
- The colour of the car
- The size of the insurer
- The time of day
! Versicherungsprämien hängen von Schadenswahrscheinlichkeiten ab.

# 6.24
? Who does not buy insurance at the average price?
+ The individuals with the lowest risk
- The individuals with the highest risk
- All individuals
- Only the insurer
! Die risikoärmsten Individuen versichern sich nicht.

# 6.24
? What is the minimum price of the insurance in the first step?
+ Average damage of the whole population
- Highest possible damage
- Zero
- Lowest willingness to pay
! Durchschnittliche Schadenshöhe der Gesamtbevölkerung = Mindestpreis.

# 6.25
? What happens to the price when more low-risk individuals leave?
+ It rises further
- It falls
- It stays the same
- It becomes zero
! The average damage of the remaining insured rises.

# 6.25
? Which people leave the insurance in this step?
+ More low-risk individuals
- High-risk individuals
- The insurers
- All men
! Weitere risikoarme Individuen versichern sich nicht.

# 6.26
? Who is insured in the equilibrium?
+ Only individuals with high risk
- Only individuals with low risk
- The whole population
- Nobody
! Im Gleichgewicht werden nur Individuen mit hohem Risiko versichert.

# 6.26
? How high are insurance prices in the equilibrium?
+ Very high
- Very low
- Zero
- Equal to the first average
! The average damage of the insured is now very high.

# 6.27
? What is the danger of voluntary insurance?
+ Large parts of the population stay uninsured
- Everyone is insured twice
- Premiums are zero
- Only the healthy are insured
! Beispiel: Krankenversicherung in den USA.

# 6.27
? How does Germany react to this danger?
+ Health insurance is compulsory
- Insurance is forbidden
- Insurance is voluntary
- Doctors work for free
! Daher Krankenversicherungspflicht in Deutschland.
''';

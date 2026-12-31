// Test questions for VWL. The format is described at parseQuestions.
const vwlQuestions = r'''
# 1.1.1
? What is the opportunity cost of a choice?
+ The value of the best alternative you give up
- The sum of all alternatives you give up
- The money you pay
- The time you need
! Only the best alternative counts, because you could have chosen only one.

# 1.1.1
? You study for 4 hours instead of working for €14 per hour. What is the opportunity cost in euros?
= 56
! 4 × 14 = 56.

# 1.1.2
? Which statement is normative?
+ The state should raise the minimum wage
- A higher price lowers demand
- Unemployment rose last year
- Rent makes up 30 % of spending
! "Should" expresses a value judgment. The other statements describe something that can be checked.

# 1.2.1
? Which question belongs to macroeconomics?
+ Why does inflation rise in a country?
- How does a bakery set its prices?
- Why does a student take a job?
- How do two firms compete in a town?
! Macroeconomics looks at the economy as a whole.

# 1.2.2
? All households save more at the same time. What can happen?
+ Firms sell less and employ fewer people
- Every household is richer at once
- Prices must rise
- Nothing changes
! What is sensible for one household can have a different effect when all do it.

# 1.3.1
? What does "ceteris paribus" mean?
+ All other influences stay the same
- All people are equal
- The market is in equilibrium
- The result is certain
! This lets a model look at one relationship at a time.

# 1.3.2
? Ice cream sales and swimming accidents rise together. What is the most likely reason?
+ Warm weather raises both
- Ice cream causes accidents
- Accidents raise ice cream sales
- It must be a mistake in the data
! The weather is a confounder. Correlation alone does not show a cause.

# 1.3.1
? What is true of an equilibrium?
+ It does not have to be fair or efficient
- It is always the best result for everyone
- It never changes
- It exists only without a state
! Equilibrium only means that the plans fit together.

# 1.4.1
? What does rational choice mean in economics?
+ Choosing the best available option by one's own preferences
- Always choosing the cheapest option
- Thinking only about money
- Predicting the future correctly
! People may have very different preferences and still choose rationally.

# 1.4.2
? Every driver picks the fastest road, and it gets congested. What do the drivers ignore?
+ The delay they cause for others
- Their own travel time
- The price of the car
- The weather
! This delay is a negative externality.

# 2.1.2
? What does Pareto efficient mean?
+ Nobody can be made better off without making someone else worse off
- Everybody has the same amount
- Nobody is poor
- The state distributes all goods
! Efficient allocations can be very unequal.

# 2.1.2
? Ada gives Ben a book that Ada does not want at all. Ben is happy about it. What is that?
+ A Pareto improvement
- A Pareto efficient state
- A negative externality
- A loss of welfare
! Ben is better off and Ada is not worse off.

# 2.1.2
? One person owns everything and wants to keep it. Can this be Pareto efficient?
+ Yes
- No, because it is unfair
- No, because others own nothing
- Only if the person is poor
! Any change would make this person worse off. Fairness is a separate question.

# 2.2.2
? 30 people take part in a fair lottery for 6 places. What is the chance of one person in percent?
= 20
! 6 ÷ 30 = 0.20.

# 2.2.1
? What does a queue reward?
+ Coming early
- The greatest need
- The highest income
- Pure luck
! First come, first served pays attention neither to need nor to willingness to pay.

# 2.2.2
? What is a weakness of a lottery?
+ It ignores how much each person values the good
- It gives some people a better chance
- It takes very long
- It works only with money
! The chances are equal, but the place may go to someone who hardly needs it.

# 2.3.1
? What does a rising price signal?
+ The good has become scarcer
- The good has become better
- Nobody wants the good
- The state fixed the price
! The signal gives sellers a reason to offer more and buyers a reason to use less.

# 2.3.2
? Which condition belongs to perfect competition?
+ No participant can influence the price alone
- One seller controls the market
- Every product is different
- Buyers know nothing about prices
! Many price takers trade the same good with good information.

# 2.4.1
? Why can a market price miss the people with the greatest need?
+ Willingness to pay also depends on income
- Prices are always too high
- Needy people do not know the price
- Markets exclude private persons
! Someone with little money can need a good urgently and still be unable to pay.

# 2.4.1
? Hospital beds are given by medical urgency. Which goal stands in front?
+ Need
- Highest payment
- Earliest arrival
- Equal chances by lot
! The rule expresses an ethical goal and not willingness to pay.

# 3.1.1
? What do you call a market with a few suppliers that react to each other?
+ An oligopoly
- A monopoly
- Perfect competition
- A cooperative
! In a monopoly there is only one supplier.

# 3.1.1
? What matters most when you define a market?
+ Which products are good substitutes
- The brand names
- The age of the firms
- The number of employees
! Region counts too: a shop far away is not a real alternative.

# 3.2.2
? Demand is $Q_D = 90 - 2p$ and supply is $Q_S = 10 + 2p$. What is the equilibrium price?
= 20
! $90 - 2p = 10 + 2p$ gives $4p = 80$.

# 3.2.2
? The price is above the equilibrium. What happens?
@ high_price
+ There is excess supply
- There is excess demand
- Supply and demand are equal
- Nobody offers anything
! Sellers offer more than buyers want at this price.

# 3.2.1
? What shifts the whole demand curve for coffee?
+ Higher incomes of the buyers
- A change in the coffee price
- A move along the curve
- Nothing can shift it
! A change of its own price only moves you along the curve.

# 3.3.1
? A price taker faces $p = 16$ and $C(q) = 10 + q^{2}$. Which quantity is best?
= 8
! The marginal cost is $2q$, and $2q = 16$ gives $q = 8$.

# 3.4.1
? The price rises by 10 % and demand falls by 4 %. What is the elasticity?
= -0.4
! $-4 / 10 = -0.4$. Demand is inelastic.

# 3.4.1
? Demand is inelastic and the price goes up. What happens to revenue?
+ It rises
- It falls
- It stays the same
- It becomes zero
! The quantity falls by a smaller percentage than the price rises.

# 3.4.2
? Someone would pay €50 for a ticket and gets it for €35. How large is the consumer surplus in euros?
@ ticket
= 15
! Willingness to pay minus price: 50 − 35 = 15.

# 3.5.1
? Demand is $p = 40 - q$ and the marginal cost is 10. Which quantity does a monopolist choose?
@ monopoly
= 15
! Marginal revenue is $40 - 2q$, and $40 - 2q = 10$ gives $q = 15$.

# 3.5.2
? How does a simple monopoly compare with competition?
+ Higher price and smaller quantity
- Lower price and larger quantity
- Higher price and larger quantity
- Same price and same quantity
! The trades that no longer take place are the deadweight loss.

# 4.1.1
? What does a ranking of three options not tell you?
+ How strongly the person prefers one option
- Which option is first
- Which option is last
- Which of two options is preferred
! Ranks show the order, not the intensity.

# 4.1.2
? Which kind of decision is easiest for majority rule?
+ A choice between two options
- A choice between three options
- A choice between many options
- None
! With three or more options the result can depend on the procedure.

# 4.1.1
? Why is it hard to compare the utility of different people?
+ There is no common scale for it
- People have no preferences
- Utility is always the same
- Utility is measured in euros
! Therefore no way of adding up preferences is the only correct one.

# 4.2.1
? What is a Condorcet winner?
+ An option that beats every other option in pairwise votes
- The option with the most first places
- The winner of a runoff
- The option nobody ranks last
! Such a winner does not always exist.

# 4.2.1
? Three equal groups rank A>B>C, B>C>A and C>A>B. Which option wins A against B?
@ condorcet
+ A
- B
- C
- It is a tie
! The first and the third group prefer A to B.

# 4.2.1
? What does the Condorcet paradox show?
+ Majorities can go in a circle although each voter is consistent
- Voters are irrational
- Every election has a clear winner
- Majority votes are always wrong
! The circle comes from adding up the votes, not from single voters.

# 4.2.2
? The majority prefers A to B, B to C and C to A. What can decide the final winner?
@ majorities
+ The order of the votes
- The names of the options
- The age of the voters
- Nothing, A always wins
! Whoever sets the agenda therefore has influence.

# 4.3.1
? What does plurality rule need to choose a winner?
+ The most first votes
- More than half of all votes
- A win in every pairwise vote
- The agreement of all
! The winner can have far less than 50 %.

# 4.3.1
? First votes: A 40 %, B 35 %, C 25 %. All C voters prefer B to A. Who wins the runoff?
@ first_votes
+ B
- A
- C
- It is a tie
! A and B reach the runoff, and B gets 35 + 25 = 60 %.

# 4.4.1
? What is a disadvantage of unanimity?
+ Every single person can block a decision
- Minorities are not protected
- Decisions are made too quickly
- Nobody has to agree
! Protection of minorities comes with veto power.

# 5.1.1
? What is a Nash equilibrium?
+ Nobody can improve by changing only their own strategy
- Everybody gets the highest possible payoff
- Both players choose the same strategy
- The sum of the payoffs is the largest
! There can be several equilibria, and they can be bad for all.

# 5.1.1
? Both choose A: (4,4). Both choose B: (3,3). Different choices: (0,0). How many Nash equilibria in pure strategies are there?
@ game_coordination
= 2 | two
! At (A,A) and at (B,B) nobody gains by switching alone.

# 5.1.1
? What is a best response?
+ The strategy with the highest payoff given what the others do
- The strategy that hurts the others most
- The strategy that is best on average
- The first strategy a player tries
! If it is the best response to everything, it is called dominant.

# 5.2.1
? What is special about the prisoner's dilemma?
+ Defecting is dominant, but both would gain from cooperating
- Cooperating is dominant
- There is no equilibrium
- There are two equally good equilibria
! What is best for each one alone leads to a worse result for both.

# 5.2.1
? Cooperating together gives (3,3), defecting together (1,1), and defecting alone gives 5 to the defector and 0 to the other. What does each player get in equilibrium?
@ game_dilemma
= 1
! Defecting is better against both choices, so both defect.

# 5.2.2
? What can make cooperation more likely?
+ Meeting again and again
- Playing only once
- Hiding what others did
- Higher rewards for defecting
! Reputation and later reactions change the incentives.

# 5.3.1
? What is a negative externality?
+ A cost for others that the actor does not pay
- A cost that the actor pays
- A loss of the actor
- A benefit for others
! Noise and pollution are typical examples.

# 5.3.1
? A trip brings the driver €12 and causes €20 of delay to others. What is the net effect for society in euros?
@ delay
= -8
! 12 − 20 = −8. The trip is attractive only for the driver.

# 5.3.2
? What is typical of a common-pool resource?
+ It is rival, and people are hard to exclude
- It is non-rival, and people are easy to exclude
- It belongs to one person
- It cannot be used up
! Fish in the open sea are an example, so overuse is a danger.

# 5.4.1
? How does a congestion toll work?
+ It makes drivers feel the delay they cause
- It forbids driving
- It makes roads wider
- It pays drivers for waiting
! The private costs move closer to the social costs.

# 6.1.1
? You win €100 with probability 0.3 and nothing otherwise. What is the expected value in euros?
@ lottery
= 30
! 0.3 × 100 = 30. This amount can never actually occur.

# 6.1.2
? What does the utility function of a risk-averse person look like?
+ Concave
- Linear
- Convex
- Constant
! Each additional euro brings less utility. Linear means risk neutral.

# 6.1.2
? Wealth is €100 or €900, each with probability 0.5, and $u(w) = \sqrt{w}$. What is the expected utility?
@ wealth
= 20
! 0.5 × 10 + 0.5 × 30 = 20.

# 6.2.1
? The expected utility is 20 and $u(w) = \sqrt{w}$. What is the certainty equivalent in euros?
= 400
! $\sqrt{400} = 20$, so €400 for certain is worth as much as the lottery.

# 6.2.1
? The expected wealth is €500 and the certainty equivalent is €400. How large is the risk premium in euros?
= 100
! 500 − 400 = 100.

# 6.2.2
? What does the St. Petersburg paradox show?
+ Expected money alone does not explain what people pay
- Lotteries are always fair
- People always want more risk
- Expected values cannot be calculated
! The expected payoff is unlimited, yet hardly anyone would pay a large sum.

# 6.3.1
? A loss of €500 occurs with probability 8 %. What is the fair premium in euros?
= 40
! 0.08 × 500 = 40.

# 6.3.2
? Which losses are hard for an insurer to pool?
+ Losses that hit many customers at once
- Many small independent losses
- Losses that are easy to predict
- Losses of different customers at different times
! A large flood is an example. Independent losses balance each other out.

# 6.4.1
? Only people with high risk buy insurance at the uniform price. What is that called?
+ Adverse selection
- Moral hazard
- Risk pooling
- Free riding
! The hidden information already exists before the contract.

# 6.4.2
? Someone stops locking the bike after insuring it. What is that called?
+ Moral hazard
- Adverse selection
- Risk premium
- Diversification
! Behaviour changes after the contract. A deductible can help.

# 7.1.1
? Which of these is a stock and not a flow?
+ Wealth
- A yearly salary
- Monthly rent income
- Interest of one year
! Wealth is measured on a date, income over a period.

# 7.1.1
? A household has assets of €60,000 and debts of €25,000. What is its net wealth in euros?
@ net_wealth
= 35000
! 60,000 − 25,000 = 35,000.

# 7.1.1
? What does the functional distribution look at?
+ The shares of labour and capital
- The incomes of single households
- The incomes of different age groups
- The tasks within a firm
! The personal distribution looks at people or households.

# 7.2.1
? What is the median of the incomes €1,000, €1,300, €1,600, €2,000 and €6,000, in euros?
@ incomes
= 1600
! It is the middle value of the ordered list.

# 7.2.1
? One person in a group suddenly earns extremely much. What changes most?
+ The mean
- The median
- Both equally
- Neither
! The median depends only on the value in the middle.

# 7.2.2
? What does the highest decile contain?
+ The 10 % of people with the highest incomes
- 10 % of all income
- The ten richest people
- All incomes above the mean
! Deciles split people into equal groups, not income.

# 7.3.2
? What does a Gini coefficient of 0 mean?
+ Everyone has the same income
- One person has everything
- Nobody has an income
- The data are missing
! Values close to 1 stand for extreme concentration.

# 7.3.1
? What does the Lorenz curve look like with perfect equality?
+ It is the diagonal
- It runs along the bottom
- It lies above the diagonal
- It is a circle
! The further it sags below the diagonal, the greater the inequality.

# 7.4.1
? Incomes are €1,200 and €4,200. A tax of €500 on the higher income pays for a transfer to the lower one. What is the new gap in euros?
@ transfer
= 2000
! 3,700 − 1,700 = 2,000. The gap shrinks by twice the transfer.

# 7.4.1
? What is the secondary distribution?
+ The distribution after taxes and transfers
- The distribution before taxes and transfers
- The distribution of wealth
- The distribution among firms
! The distribution before the state steps in is called primary.

# 8.1.2
? Which number measures innovation input?
+ Spending on research and development
- Number of new products
- Sales of new products
- Number of patents
! The others measure results. High spending does not guarantee any.

# 8.1.1
? A firm offers a phone with a new kind of display. What kind of innovation is that?
+ A product innovation
- A process innovation
- Only an invention
- Diffusion
! What the buyer receives has changed.

# 8.1.2
? Why are patent numbers an imperfect measure of innovation?
+ Not every invention is patented, and patents differ in value
- Patents are secret
- Patents have nothing to do with inventions
- Every firm has the same number
! They are useful, but only together with other numbers.

# 8.2.1
? Profit is €30,000 without and €70,000 with an innovation that costs €25,000. What is the net gain in euros?
= 15000
! The additional profit is 40,000, minus 25,000.

# 8.2.1
? What decides whether innovating pays off?
+ The additional profit compared with not innovating
- The total profit after the innovation
- The number of employees
- The profit of last year
! A firm that already earns a lot may gain little.

# 8.3.1
? What does it mean that knowledge is non-rival?
+ One person's use does not reduce it for others
- Nobody competes in research
- It is always free
- Others can be kept from using it
! Therefore knowledge easily spreads to others.

# 8.3.2
? What is a disadvantage of patents?
+ They reduce competition for some time
- They forbid inventing
- They last forever
- They make copying easier
! They reward inventors, but prices can be higher until they end.

# 8.3.1
? Research costs €2 million, society gains €5 million, the firm gains €1 million. What will a firm that looks only at profit do?
@ research
+ Not do the research
- Do the research
- Do twice as much research
- Give the result away
! The firm would lose €1 million, although society would gain €3 million.

# 8.4.1
? Output rises from 200 to 230 with the same capital and labour. By how many percent does total factor productivity rise?
= 15
! 230 ÷ 200 = 1.15.

# 8.4.2
? What is a general-purpose technology?
+ One that is used in many sectors
- One that is free for all
- One that solves only one task
- One that needs no training
! Electricity and computers are examples.

# 10.1.1
? Which two properties does a pure public good have?
+ Non-rival and non-excludable
- Rival and excludable
- Non-rival and excludable
- Rival and non-excludable
! These are the properties of the good. Who provides it does not matter.

# 10.1.1
? What kind of good is a streaming service with a password?
+ A club good
- A private good
- A public good
- A common-pool resource
! Many can watch at once, but people who do not pay are excluded.

# 10.1.1
? What kind of good is a sandwich?
+ A private good
- A club good
- A public good
- A common-pool resource
! Only one person can eat it, and others can be excluded.

# 10.2.1
? Three neighbours value a lamp at €50, €80 and €60. It costs €170. What is the net surplus in euros?
@ lamp
= 20
! 190 − 170 = 20, so it is worth building.

# 10.2.1
? How do you find society's willingness to pay for a public good?
+ Add up what all people would pay
- Take the highest single value
- Take the average
- Take the market price
! Everyone uses the same quantity, so all values count together.

# 10.3.1
? What is a free rider?
+ Someone who uses a public good without contributing
- Someone who pays for others
- Someone who uses only private goods
- Someone who votes against every project
! It works because nobody can be excluded.

# 10.3.2
? What often happens when a public good is paid for by voluntary contributions?
+ Too little of it is provided
- Too much of it is provided
- Exactly the efficient amount is provided
- Everyone pays the same
! Each person hopes that the others will pay.

# 10.4.1
? The values are €150, €60 and €60, the cost is €240 and is shared equally. What does a majority vote decide?
@ vote_values
+ No, although the project is worthwhile
- Yes, and the project is worthwhile
- No, and the project is not worthwhile
- Yes, although the project is not worthwhile
! Each would pay €80, so two vote no. The total value is €270 and higher than the cost.

# 10.4.2
? People are asked how much they value a project and must pay accordingly. What are they likely to say?
+ Less than the true value
- More than the true value
- Exactly the true value
- Nothing at all
! A lower answer means a lower payment.

# 10.4.1
? Voters decide on a project but do not have to pay for it. What is the danger?
+ They approve projects that cost more than they bring
- They reject every project
- They do not vote
- They value the project correctly
! The cost is missing from their decision.
''';

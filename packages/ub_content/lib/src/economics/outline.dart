// The order of the lectures: under which topic each page stands. A topic begins at its first page.
// A page alone in its topic needs no name of a topic: it stands on the level of the topics itself.

const _alone = '';

const bwlOutline = <int, Map<int, String>>{
  1: {
    9: _alone, 10: 'History of business administration', 16: 'Start-ups in numbers', 18: 'The region and its university',
    21: 'What entrepreneurship is', 24: 'Theories of the entrepreneur', 30: _alone, 31: 'People, success and failure', 33: 'Questions before founding',
  },
  2: {
    3: 'Technology and change', 6: 'What an industrial revolution is', 8: 'First industrial revolution', 13: 'Second industrial revolution', 18: 'Third industrial revolution',
    21: 'The three revolutions compared', 25: 'Fourth industrial revolution?', 30: 'Digital transformation', 37: 'Evolution or revolution', 39: 'What it means for Germany',
  },
  3: {
    4: 'Legal forms', 10: 'Choosing a legal form', 13: 'Basics of taxation', 16: 'Principles of taxation', 19: 'What the state does with the money', 21: 'Public charges',
    23: 'Kinds of taxes', 26: 'Terms of taxation', 32: 'Taxes on earnings', 35: 'Legal forms and taxes compared', 37: 'Exercises',
  },
  4: {
    4: 'Controlling', 7: 'Planning', 9: 'Budgeting', 11: _alone, 12: 'Supply of information', 16: 'External accounting', 19: 'The balance sheet', 22: 'The cash flow statement',
    25: 'The profit and loss statement', 31: 'Exercises',
  },
  5: {
    4: 'Internal accounting', 7: 'Cost accounting: overview', 9: 'Cost types', 14: 'Cost centres', 16: 'Cost objects', 21: 'Our fictional example', 24: 'Examples from companies',
    26: 'Process costing', 28: 'Profit calculations', 34: 'Decision calculations', 39: _alone,
  },
  6: {
    4: 'Financing: basics', 8: 'Financing with equity', 10: 'Financing with debt', 14: _alone, 15: 'Golden rule and liquidity', 18: 'Investment: basics',
    21: 'Static methods', 23: 'Dynamic methods', 27: 'Qualitative aspects',
  },
  7: {
    3: 'From the idea to the business', 5: 'Brainstorming', 8: 'The six thinking hats', 11: 'Morphological box', 15: _alone, 16: 'Design thinking', 18: 'Evaluating and presenting',
    21: 'Business Model Canvas: overview', 25: 'The nine fields', 34: _alone, 35: 'Strategy through business models',
  },
  8: {
    3: 'Where the topic fits', 5: 'Why companies innovate', 12: 'Why society needs innovation', 14: 'Terms', 18: 'Course of an innovation', 21: 'From the idea to success',
    24: 'Resistance', 29: 'Success factors', 31: 'Failure factors', 33: _alone,
  },
  9: {
    3: 'Procurement: basics', 6: 'Demand planning', 8: _alone, 9: 'Supplier policy', 12: 'Logistics', 16: 'Logistics systems', 18: 'Production', 21: 'Production planning', 23: _alone,
  },
};

const vwlOutline = <int, Map<int, String>>{
  1: {5: 'What economics is', 7: 'The three levels', 10: 'Why it is difficult', 13: 'Questions and methods'},
  2: {2: 'Allocation', 4: 'Values and rules', 7: 'Mechanisms of allocation', 15: 'The market price mechanism', 17: 'Perfect and imperfect markets', 19: _alone, 20: _alone, 21: _alone},
  3: {3: 'Competition and markets', 6: 'Types of competition', 9: 'Demand', 12: 'Supply', 16: 'Market equilibrium', 19: 'Changes in costs', 22: _alone, 23: _alone},
  4: {5: 'Conflicts of interest', 17: 'Collective decisions', 23: 'The Condorcet paradox', 35: 'Majority vote with runoff', 45: _alone, 49: _alone},
  5: {
    2: 'Everyday coordination problems', 5: 'Economic coordination problems', 7: 'The invisible hand and its limits', 9: 'Example: oil production', 17: 'Prisoner’s dilemma',
    24: 'Several good results', 28: _alone, 29: 'Common resources and public goods', 32: 'Solving coordination problems',
  },
  6: {3: 'Risk', 7: 'Decisions under risk', 11: 'Insurance in the model', 17: 'Why insurance?', 22: 'Adverse selection'},
  7: {2: 'Values and justice', 5: _alone, 6: 'Measuring distribution', 9: 'Distribution in Germany', 11: 'What the state may do', 13: 'What the state does'},
  8: {
    3: 'Kinds of innovation', 7: 'How innovations arise', 9: 'Measuring innovation', 11: 'Innovation in Germany', 14: 'Effects on companies', 16: 'Incentives to innovate', 23: _alone,
    24: 'Effects on the economy', 27: _alone, 28: _alone,
  },
  10: {3: 'Free riding', 8: 'Public goods', 13: 'Provision of public goods', 19: 'Surveys', 21: 'Example: the dishwasher', 32: 'Private provision', 41: 'Decision by vote', 48: 'Payment by willingness to pay', 55: _alone},
};

// A point with a colon at its end has the points behind it below it, up to the next one with a colon. On these
// pages its points end earlier: the number of the last one, counted among all points of the page.
const bwlLastPoints = {'4.18': 5, '5.6': 7, '5.14': 4, '6.7': 5};

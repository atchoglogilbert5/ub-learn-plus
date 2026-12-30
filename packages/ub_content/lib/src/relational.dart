final _expression = RegExp(r'⟦(.+?)⟧');
final _token = RegExp(
  r"(?:\[([^\]]*)\])?𝒢\[([^\]]*)\]|([πσρ])\[([^\]]*)\]|('[^']*'|[A-Za-z][\w-]*(?:\.[A-Za-z]\w*)?)|([⋈×÷−∪∩←∧∨¬≠≤≥])|‹([^›]+)›|(,)|([πσρ𝒢])", unicode: true);
const _signs = {
  'π': r'\pi', 'σ': r'\sigma', 'ρ': r'\rho', '⋈': r'\bowtie', '×': r'\times', '÷': r'\div', '−': '-', '∪': r'\cup', '∩': r'\cap',
  '←': r'\leftarrow', '∧': r'\land', '∨': r'\lor', '¬': r'\neg', '≠': r'\ne', '≤': r'\le', '≥': r'\ge',
};

/// Turns relational algebra between ⟦ and ⟧ into LaTeX. It is written the way it is read,
/// with the lower index in square brackets: ⟦π[title](σ[minutes ≥ 90](Film ⋈ Rating))⟧ or
/// ⟦[director]𝒢[count(filmID)](Film)⟧. Keys are underlined with ‹ and ›: ⟦Film(‹filmID›, title)⟧.
/// tool/check_databases.py calculates these expressions.
String relational(String source) => source.replaceAllMapped(_expression, (match) => _tex(match[1]!));

String _tex(String expression) => expression.replaceAllMapped(_token, (match) => switch (match) {
  _ when match[2] != null => '${match[1] == null ? '' : '{}_{${_tex(match[1]!)}}'}\\mathcal{G}_{${_tex(match[2]!)}}',
  _ when match[3] != null => '${_signs[match[3]]}_{${_tex(match[4]!)}}',
  _ when match[5] != null => '\\text{${match[5]}}',
  _ when match[6] != null => '${_signs[match[6]]} ',
  _ when match[7] != null => '\\underline{\\text{${match[7]}}}',
  _ when match[8] != null => r',\,',
  // A single sign, as in "the selection ⟦σ⟧".
  _ => match[9] == '𝒢' ? r'\mathcal{G}' : '${_signs[match[9]]} ',
});

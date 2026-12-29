const Map<String,List<List<String>>> tables = {
  '1.1': [[r"$A$",r"$B$",r"$\neg A$",r"$A\land B$",r"$A\lor B$",r"$A\Rightarrow B$",r"$A\Leftrightarrow B$"],['0','0','1','0','0','1','1'],['0','1','1','0','1','1','0'],['1','0','0','0','1','0','0'],['1','1','0','1','1','1','1']],
  '1.2': [[r"$A$",r"$B$",r"$A\Rightarrow B$",r"$B\Rightarrow A$",r"$\neg B\Rightarrow \neg A$"],['0','0','1','1','1'],['0','1','1','0','1'],['1','0','0','1','0'],['1','1','1','1','1']],
  '1.4': [[r"$A$",r"$B$",r"$A\Rightarrow B$",'Violation'],['0','0','1','0'],['0','1','1','0'],['1','0','0','1'],['1','1','1','0']],
  '1.5': [['Original','Negation'],[r"$\forall x: P(x)$",r"$\exists x: \neg P(x)$"],[r"$\exists x: P(x)$",r"$\forall x: \neg P(x)$"]],
  '2.1': [[r"$x\in A$",r"$x\in B$",r"$A\cup B$",r"$A\cap B$",r"$A\setminus B$"],['0','0','0','0','0'],['0','1','1','0','0'],['1','0','1','0','1'],['1','1','1','1','0']],
  '3.1': [['Property','Criterion'],['Reflexive',r"$xRx$"],['Symmetric',r"$xRy \Rightarrow yRx$"],['Antisymmetric',r"$xRy$ and $yRx \Rightarrow x=y$"],['Transitive',r"$xRy$ and $yRz \Rightarrow xRz$"]],
  '4.3': [[r"$n$",'0','1','2','3','4','5','6'],[r"$F_{n}$",'0','1','1','2','3','5','8']],
  '5.2': [['Selection','Count'],['Ordered, repetition',r"$n^{k}$"],['Ordered, distinct',r"$n!/(n-k)!$"],['Unordered, distinct',r"$C(n,k)$"]],
  '6.1': [[r"$n / k$",'1','2','3','4'],['1','1','0','0','0'],['2','1','1','0','0'],['3','1','3','1','0'],['4','1','7','6','1']],
  '6.6': [['Binary position',r"$2^{3}$",r"$2^{2}$",r"$2^{1}$",r"$2^{0}$"],['Digit','1','0','1','1'],['Value','8','0','2','1']],
  '10.3': [['Quantity','How to find'],['Rank','Pivot columns'],['Nullity','Free variables'],['Domain dim.','Column count']],
};

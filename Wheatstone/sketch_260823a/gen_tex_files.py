tex = [
           r'\documentclass{standalone}',
           r'\usepackage{xcolor}',
           r'\begin{document}',
           r'\color{lightgray}',
           'empty',
           r'\end{document}',
      ]


symbols = [
            #Junction Rule
            r'$\sum I_{in} = \sum I_{out}$',

            # Loop Rule
            r'$\sum V = 0$',

            # Titles
            r'\textbf{Junction Equations}',
            r'\textbf{Loop Equations}',

            # The only effect on these is fading so I don't need individual terms
        ]

equations = [
                # Junction Equations
                'I_{tot} = I_1 + I_2',
                'I_2 = I_5 + I_4',
                'I_3 = I_5 + I_1',
                'I_{tot} = I_3 + I_4',

                # Loops Equations
                '20 - 15I_1 - 10I_3 - 5I_{tot} = 0',
                '20 - 10I_2 - 15I_4 - 5I_{tot} = 0',
                '15I_1 - 10I_2 + 5I_5 = 0',
            ]

# tokenize every eq and add it to a set
# because this is all the unique terms of every equation

terms = set()
for eq in equations:
    tokens = terms.update(eq.split())
    symbols.append(f'${eq}$')

# add to synbols
for term in terms:
    symbols.append(f'${term}$')

for i, symbol in enumerate(symbols):
    with open(f'{i}.tex', 'w') as f:
        tex[4] = symbol
        print("\n".join(tex), file=f)
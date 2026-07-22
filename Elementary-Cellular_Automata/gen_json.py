"""
Generates a json file of json arrays of the digits of binary numbers from [0, N).
Plus an additional field for the length.
Pass n as command-line arg. It can be at maximum 256 (representable by 8 bits).
"""

import json
import sys

data = {}
n = int(sys.argv[1]) 
data['length'] = n  
for i in range(n):
    # Source - https://stackoverflow.com/a/10411108 - for formatting int as binary
    data[i] = list(reversed(list(map(int, '{0:08b}'.format(i)))))

json_str = json.dumps(data, indent=4)
with open("output.json", "w") as f:
    json.dump(data, f, indent=4)
print('generated output.json')
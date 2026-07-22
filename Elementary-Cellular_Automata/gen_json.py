import json

data = {}
for i in range(256):
    # Source - https://stackoverflow.com/a/10411108 - for formatting int as binary
    data[i] = list(reversed(list(map(int, '{0:08b}'.format(i)))))

json_str = json.dumps(data, indent=4)
# print(json_str)

with open("output.json", "w") as f:
    json.dump(data, f, indent=4)
print('generated output.json')
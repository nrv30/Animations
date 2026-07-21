import json

data = {}
for i in range(10):
    # Source - https://stackoverflow.com/a/10411108
    # Posted by eumiro, modified by community. See post 'Timeline' for change history
    # Retrieved 2026-07-21, License - CC BY-SA 4.0
    data[i] = list('{0:08b}'.format(i))

json_str = json.dumps(data, indent=4)
# print(json_str)

with open("output.json", "w") as f:
    json.dump(data, f, indent=4)
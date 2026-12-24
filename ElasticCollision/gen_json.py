import json

width = 800
height = 600
padding = width*.15
p1 = {"x": padding, "y": height/2}
p2 = {"x": width-padding, "y": height/2}
c1 = 0xFF66BFFF
c2 = 0xFFFF6DC2
data = [
{"name": "scene1", "velocity":{"x":8, "y":0}, "position": p1, "color": c1, "mass":10, "velocity2":{"x":0, "y":0},  "position2":{"x": width*.5, "y": height/2}, "color2": c2, "mass2":20},
{"name": "scene2", "velocity":{"x":0, "y":0}, "position": {"x": width*.5, "y": height/2}, "color": c1, "mass":10, "velocity2":{"x":-8, "y":0}, "position2":p2, "color2": c2, "mass2":20},
{"name": "scene3", "velocity":{"x":8, "y":0}, "position": p1, "color": c1, "mass":10, "velocity2":{"x":-8, "y":0}, "position2":p2, "color2": c2, "mass2":20},
{"name": "scene4", "velocity":{"x":8, "y":0}, "position": p1, "color": c1, "mass":10, "velocity2":{"x":-8, "y":0}, "position2":p2, "color2": c2, "mass2":10},
{"name": "scene1", "velocity":{"x":16, "y":0}, "position": p1, "color": c1, "mass":10, "velocity2":{"x":0, "y":0},  "position2":{"x": width*.5, "y": height/2}, "color2": c2, "mass2":20}
]

json_str = json.dumps(data, indent=4)
print(json_str)
with open("output.json", "w") as f:
    json.dump(data, f, indent=4)
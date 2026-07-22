import java.util.BitSet;

JSONObject rules;
JSONArray rule;
int cells;
int gens;
BitSet prev;
BitSet curr;
boolean first;

void setup() 
{
  size(1400, 600);
  background(0xFF00FFFF);
  noStroke();
  rules = loadJSONObject("output.json");
  rule = rules.getJSONArray("90");
  cells = width / 10;
  gens = height / 10;
  prev = new BitSet();
  curr = new BitSet(cells);
  curr.set(cells / 2); // set the middle cell to true
  first = true;
}

void draw() 
{

  if (frameCount > gens) {
    noLoop();
  }

  for (int i = 1; i < cells-1; ++i) {
    
    if (!first) {
      boolean p = prev.get(i - 1);
      boolean q = prev.get(i);
      boolean r = prev.get(i + 1);
      
      int idx = 0;
      idx += p ? 4 : 0;
      idx += q ? 2 : 0;
      idx += r ? 1 : 0;

      boolean next = (int)rule.get(idx) == 1 ? true : false;        
      curr.set(i, next);
    }
    
    if (curr.get(i)) {
      fill(0xFFFF0000);
    }
    else {
      fill(0xFF00FFFF);
    }
    rect(i*10, frameCount*10, 10, 10);
  }
  first = false;
  prev = (BitSet)curr.clone();
  curr.clear();
}

import java.util.BitSet;

JSONObject rules;
JSONArray rule;
int cells;
int gens;
BitSet prev;
BitSet curr;
boolean first;
int ruleCount;

void setup()
{
  size(1400, 600);
  background(0xFF00FFFF);
  noStroke();
  rules = loadJSONObject("output.json");
  cells = width / 10;
  gens = height / 10;
  prev = new BitSet();
  curr = new BitSet(cells);
  first = true;
  ruleCount = 0;
  seed();
}

void draw() 
{
  if ((frameCount % gens) == 0) {
    // noLoop();
    seed();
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
    rect(i*10, (frameCount % gens) *10, 10, 10);
  }
  first = false;
  prev = (BitSet)curr.clone();
  curr.clear();
}

void seed()  //<>//
{
  println("reached here");
  ruleCount++;
  if (ruleCount >= 256)
    noLoop();
  rule = rules.getJSONArray(nf(ruleCount));
  curr.clear();
  curr.set(cells / 2); // set the middle cell to true
  first = true;
}

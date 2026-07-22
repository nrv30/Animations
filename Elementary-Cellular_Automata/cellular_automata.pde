import java.util.BitSet;

size(1400, 600);
background(0xFF00FFFF);

noStroke();

int width = 1400; // you have to make it really wide for some reason
int height = 600;

JSONObject rules = loadJSONObject("output.json");
JSONArray rule = rules.getJSONArray("90");

//for (int i = 0; i < rule.size(); ++i) {
//  println("Rule at i is " + rule.get(i));
//  if ((int)rule.get(i) == 1) {
//    println("found");
//  }
//}

//exit();

int cells = width / 10;
int gens = height / 10;

BitSet prev = new BitSet();
BitSet curr = new BitSet(cells);

curr.set(cells / 2); // set the middle cell to true
boolean first = true;

for (int j = 0; j < gens; ++j) {
  // println("-------------------------");
  for (int i = 1; i < cells-1; ++i) {
    
    if (!first) {
      boolean p = prev.get(i - 1);
      boolean q = prev.get(i);
      boolean r = prev.get(i + 1);
      
      int idx = 0;
      idx += p ? 4 : 0;
      idx += q ? 2 : 0;
      idx += r ? 1 : 0;
      
      int pnum = p ? 1 : 0;
      int qnum =  q ? 1 : 0;
      int rnum = r ? 1 : 0;
      // System.out.printf("i: %d, p: %d, q: %d, r: %d, -> idx: %d\n", i, pnum, qnum, rnum, idx);
      // boolean expr = p | q | r;
      boolean next = (int)rule.get(idx) == 1 ? true : false;
              
      curr.set(i, next);
    }
    
    if (curr.get(i)) {
      fill(0xFFFF0000);
    }
    else {
      fill(0xFF00FFFF);
    }
    rect(i*10, j*10, 10, 10);
  }
  println("-------------------------");
  first = false;
  prev = (BitSet)curr.clone();
  curr.clear();
}

noLoop();

// saveFrame("f_254.png");
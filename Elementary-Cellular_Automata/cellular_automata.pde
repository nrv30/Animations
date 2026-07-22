import java.util.BitSet;

enum PHASE {
  AUTOMATA_PHASE,
  WAIT_PHASE,
  NONE,
}

JSONObject rules;
JSONArray rule;
int cells;
int maxGens;
BitSet[] rows;
int prevIdx;
int currIdx;
boolean first;
int ruleCount;
int genCount;
Timer automataTimer;
Timer waitTimer;
PHASE phase;

void setup() {
  frameRate(24);
  size(1400, 600);
  // background(0xFF00FFFF);
  noStroke();
  textSize(128);
  
  rules = loadJSONObject("output.json");
  cells = width / 10;
  maxGens = height / 10;
  
  rows = new BitSet[maxGens];
  for (int i = 0; i < maxGens; ++i) {
    rows[i] = new BitSet(cells);
  }
  ruleCount = 29;
  
  automataTimer = new Timer(60); // 2.5 s
  waitTimer     = new Timer(24); // 0.5 s 

  phase = PHASE.NONE;
  // moveNext();
}

void draw() {
  background(0xFF00FFFF);
  if (phase == PHASE.NONE) {
    moveNext();
  } else if (phase == PHASE.AUTOMATA_PHASE) {
    if (automataTimer.updateTimer()) {
      phase = PHASE.WAIT_PHASE;
      waitTimer.cleanTimer();
    } else {
      step();
    }
      renderAutomata();
  } else if (phase == PHASE.WAIT_PHASE) {
    if (waitTimer.updateTimer()) {
      moveNext();
    } else {
      renderAutomata();
      float t = ((float)waitTimer.framesElapsed) / (float)waitTimer.maxFrames;
      fill(0, 0, 0, (int)(t * 255));
      text("Rule " + ruleCount, 40, 120);
    }
  }
}

void step() { //<>//
  for (int cell = 1; cell < cells-1; ++cell) {
    if (!first) {
      // if (prevIdx == -1) return;
      boolean p = rows[prevIdx].get(cell - 1);
      boolean q = rows[prevIdx].get(cell);
      boolean r = rows[prevIdx].get(cell + 1);
      
      int binIdx = 0;
      binIdx += p ? 4 : 0;
      binIdx += q ? 2 : 0;
      binIdx += r ? 1 : 0;

      boolean next = (int)rule.get(binIdx) == 1 ? true : false;        
      rows[currIdx].set(cell, next);
    } 
  }
  first = false;
  ++prevIdx;
  ++currIdx;
  ++genCount;
}

void renderAutomata() {
  for (int local_gen_count = 0; local_gen_count < genCount; ++local_gen_count) { //<>//
    for (int cell = 1; cell < cells-1; ++cell) { //<>//
      if (rows[local_gen_count].get(cell)) {
        fill(0xFFFF0000);
      } else {
        fill(0xFF00FFFF);
      }
      rect(cell * 10, local_gen_count * 10, 10, 10);
    }
  } //<>//
}

void moveNext() { //<>//
  ruleCount++;
  if (ruleCount >= 256)
    noLoop();
    
  rule = rules.getJSONArray(nf(ruleCount));
  currIdx = genCount = 0;
  prevIdx = -1;
  for (int i = 0; i < maxGens; ++i) {
    rows[i].clear();
  }
  rows[0].set(cells / 2); // set the middle cell to true -- seed it
  first = true;
  phase = PHASE.AUTOMATA_PHASE; 
  automataTimer.cleanTimer();
}

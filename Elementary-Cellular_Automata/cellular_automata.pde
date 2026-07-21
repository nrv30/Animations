import java.util.BitSet;

size(1280, 600);
background(0xFF00FFFF);

noStroke();

int width = 1280; // you have to make it really wide for some reason
int height = 600;

int cells = width / 10;
int gens = height / 10;

BitSet prev = new BitSet();
BitSet curr = new BitSet(cells);

curr.set(cells / 2); // set the middle cell to true
boolean first = true;

for (int j = 0; j < gens; ++j) {
  for (int i = 1; i < cells-1; ++i) {
    
    if (!first) {
      boolean p = prev.get(i - 1);
      boolean q = prev.get(i);
      boolean r = prev.get(i + 1);
      boolean expr = p | q | r;
              
      curr.set(i, expr);
    }
    
    if (curr.get(i)) {
      fill(0xFFFF0000);
    }
    else
    fill(0xFF00FFFF);
    rect(i*10, j*10, 10, 10);
  }
  first = false;
  prev = (BitSet)curr.clone();
  curr.clear();
}

// saveFrame("f_254.png");

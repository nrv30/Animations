float a = 0;
float b = 10;
float minN = 3;
float maxN = 30;
float n;
float animLength;
float fps;

float f(float x) {
  return pow(x, 2);
}

void drawCurve(float x_axis, float y_axis) {
  float sampleMax = 20; // arbitrary number that resulted in a smooth graph
  float maxY = f(sampleMax);
  float y_u = y_axis / maxY;
  float x_u = x_axis / sampleMax;
  beginShape(LINES);
  for (float i = a; i < sampleMax; i+=.01) {
    float x = x_u*i;
    float y = f(i)*y_u;
    vertex(x, y);
    // circle(x, y, 10);
  }
  //vertex(0, 0); vertex(100, 50);
  //vertex(250, 150);
  endShape();
}

void drawPoints(float x_axis, float y_axis) {
  float maxY = f(n);
  float y_u = y_axis / maxY;
  float x_u = x_axis / n;
  for (float i = a; i < n; i++) {
    float x = x_u*i;
    float y = f(i)*y_u;
    fill(0xFFFF0000);
    circle(x, y, 10);
  } 
}

void drawBoxes(float x_axis, float y_axis) {
  float maxY = f(n);
  float y_u = y_axis / maxY;
  float x_u = x_axis / (float)n;
  float deltaX = x_u;
   if (n > 10) {
     println("b-a: " + (b-a));
     println("n: " + n); 
    println("x_u: " + x_u);
    println("dx: " + deltaX);
   }
  for (float i = 0; i < n; i++) { //<>//
    float x = i*x_u;
    //float y1 = f((float)i)*y_u;
    float y = f(i+1)*y_u;
    fill(color(37, 150, 190));
    rect(x, 0, deltaX, y);
  }
}

void setup() {
  fps = 30;
  frameRate(fps);
  size(960, 540);
  n = minN;
  animLength = 5*fps;
}

void draw() {
  if (frameCount >= animLength) {
    noLoop();
  }
  n = lerp(minN, maxN, frameCount / animLength);
  background(200);
  // ensure the origin of the screen is in the center
  translate(0, height);
  scale(1, -1);
  translate(width*0.10, height*0.10);
  
  // draw axis 
  float y_axis = height*0.8;
  float x_axis = width*0.8;
  line(0, 0, 0, y_axis);
  line(0, 0, x_axis, 0);
  
  // draw stuff
  drawBoxes(x_axis, y_axis);
  drawCurve(x_axis, y_axis);
  drawPoints(x_axis, y_axis);
  
  saveFrame("###-frame.png");
}

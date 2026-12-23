float T;
float fps;
float dt;
float currentTime;
float r;
PVector pos;
float omega; // angular frequency
float v_mag;
PVector v;
float theta;
float theta_t;
float vecScale = 0.7;
float a_c_mag;
PVector a_c;
int counter = 0;

enum DIRECTION {
    OUT,
    IN,
};

void setup() {
   fps = 30;
   frameRate(fps);
   dt = 1/fps;
   size(800, 600);
   
   r = min(width, height)*0.25;
   // unit = r_px / 5;
   T = 5;
   omega = 2*PI/T; 
   
   v_mag = omega*r*vecScale;
   v = new PVector();
   
   a_c_mag = (v_mag*v_mag/r);
   a_c = new PVector();  
   
   pos = new PVector();
   currentTime = 0;
}


void drawVector(PVector origin, PVector vec, float theta, color c, DIRECTION d, String label) {
  strokeWeight(8);
  stroke(0xFFFF00FF);
  
  stroke(c);
  float headSize = 12;
    
  float ex = origin.x + vec.x;
  float ey = origin.y + vec.y;
  line(origin.x, origin.y, ex, ey);
  fill(0xFF000000);
  //text(label, lerp(origin.x, ex, 0.5), lerp(origin.y+50, ey, 0.5));
   
  float baseAngle = (d == DIRECTION.IN) ? theta+PI : theta;
  
  float leftAngle  =  baseAngle+PI/6;
  float rightAngle =  baseAngle+-PI/6;

  float lx = ex - headSize * cos(leftAngle);
  float ly = ey - headSize * sin(leftAngle);

  float rx = ex - headSize * cos(rightAngle);
  float ry = ey - headSize * sin(rightAngle);
  
  
  beginShape();
    vertex(ex, ey);
    vertex(lx, ly);
    vertex(rx, ry);
  endShape(CLOSE);
  
  textSize(24);
  pushMatrix();
  translate(ex, ey);
  rotate(theta);
  text(label, 20, 20);
  popMatrix();
  
}

void draw() {
  background(200);
  translate(width*0.5, height*0.5);
  currentTime += dt;
  float t = currentTime / T;
  if (t >= 1) {
    currentTime = 0;
    counter++;
    if (counter == 2)
      noLoop();
  }
  
  theta = omega*currentTime;
  pos.set(r*cos(theta), r*sin(theta));
  
  fill(0xFFd2d5e8);
  stroke(0xFF000000);
  strokeWeight(2);
  circle(0, 0, r*2);
  
  fill(0xFF00FFFF);
  circle(pos.x, pos.y, 20);
    
  a_c.set(a_c_mag*cos(theta), a_c_mag*sin(theta));
  a_c.mult(-1);
  theta_t = theta+PI*0.5;
  v.set(v_mag*cos(theta_t), v_mag*sin(theta_t));
  drawVector(pos, a_c, theta, 0xFF00FF00, DIRECTION.IN, "a_c");
  drawVector(pos, v, theta_t, 0xFFFF00FF, DIRECTION.OUT, "v_t");
  saveFrame("const/##-Frame.tif");
}
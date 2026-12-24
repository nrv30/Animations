  pixelDensity(1);
 size(800, 800);

 float circleMaxRadius = 100;
 
 pushMatrix();
  translate(width/2, height/2);
  scale(1, -1);

PShape hexagon = createShape();
  
  float mag = 100;
  PVector curr = new PVector(circleMaxRadius * cos(PI/6), circleMaxRadius * sin(PI/6));
  PVector corners[] = new PVector[6];
  
  corners[0] = curr.copy();
  for (int i = 1; i < 6; ++i) {
    float angle = radians(60.0);
    curr = curr.copy().rotate(angle);
    corners[i] = curr.copy(); 
  }
  
  circle(0, 0, circleMaxRadius*2);
  
  hexagon.beginShape();
  hexagon.fill(0xFFFF0000);
  int currThing = 0;
  int samples = 100;
  int samplesPerSegment = samples / 6;
  for (int i = 0, segment = 0; segment < 6; ++i) {
     //<>// //<>//
    float t = (float)i / samplesPerSegment;
    float x = lerp(corners[segment].x, corners[(segment+1) % 6].x, t);
    float y = lerp(corners[segment].y, corners[(segment+1) % 6].y, t);
    hexagon.vertex(x, y);
    
    if (i == samplesPerSegment-1) {
      ++segment;
      i = 0;
    }
  }
   //<>// //<>//
  //  currThing++;
  //for (float i = 0; i < samplesPerSegment; ++i) {
  //  float t = i / samplesPerSegment; 
  //  float x = lerp(corners[currThing].x, corners[(currThing+1) % 6].x, t);
  //  float y = lerp(corners[currThing].y, corners[(currThing+1) % 6].y, t);
  //  vertex(x, y);
  //}
  endShape();
  
  shape(hexagon, 0, 0);
  
  popMatrix();

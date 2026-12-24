Circle c1 = null;
Circle c2 = null;
int head  = 0; // a index into the secenes array
boolean sceneCompleted = false;
JSONArray scenes;
String sceneName = null;
void setup() {
  frameRate(30);
  size(800, 600);
  scenes = loadJSONArray("output.json");
  //for (int i = 0; i < scenes.size(); i++) {
  //  JSONObject scene = scenes.getJSONObject(i);
  //  println(scene.getJSONObject("velocity").getFloat("x"));
  //}
  JSONObject scene = scenes.getJSONObject(head);
  initCircles(scene); //<>//
  println(c1.mass + c2.mass);
  sceneName = scene.getString("name");
}

void draw(){
  background(200, 200, 200);
  
  if (!sceneCompleted) {
    c1.update();
    c2.update();
    
    if (collision(c1, c2)) {
      computeFinalVelocities(c1, c2);
    }
    if (outOfBounds()) {
      sceneCompleted = true;
    }
    
    c1.render();
    c2.render();
    fill(0x00000000);

    
    float padding = width*0.10;
    String s = String.format("V_B = %s\nV_P = %s", nfp(c1.velocity.x, 1, 3), nfp(c2.velocity.x, 1, 3));
    text(s, width-250, padding, 280, 320);
    
  } else {
    if (head == scenes.size()-1) {
      noLoop();
    } else {
      head++;
      JSONObject scene = scenes.getJSONObject(head);
      initCircles(scene);
      sceneName = scene.getString("name");
      sceneCompleted = false;
    }
  }
  saveFrame("Frame-###.tif");

}

void initCircles(JSONObject scene) {
  JSONObject v1 = scene.getJSONObject("velocity"); //<>//
  JSONObject v2 = scene.getJSONObject("velocity2");
  
  JSONObject p1 = scene.getJSONObject("position");
  JSONObject p2 = scene.getJSONObject("position2");
  
  c1 = new Circle(new PVector(v1.getFloat("x"), v1.getFloat("y")), new PVector(p1.getFloat("x"), p1.getFloat("y")), scene.getInt("color"), scene.getFloat("mass"));
  c2 = new Circle(new PVector(v2.getFloat("x"), v2.getFloat("y")), new PVector(p2.getFloat("x"), p2.getFloat("y")), scene.getInt("color2"), scene.getFloat("mass2"));
  
}


boolean outOfBounds() {
  if (c1.pos.x + c1.radius > width || c1.pos.x - c1.radius < 0) {
    return true;
  } else if (c2.pos.x + c2.radius > width || c2.pos.x - c2.radius < 0) {
    return true;
  }else {
    return false;
  }
}

boolean collision (Circle c1, Circle c2) {
  if (dist(c1.pos.x, c1.pos.y, c2.pos.x, c2.pos.y) < c1.radius+c2.radius) {
    return true;
  } else {
    return false;
  }
}

void computeFinalVelocities (Circle c1, Circle c2) {
  float v1FinalX = (c1.mass-c2.mass)/(c1.mass + c2.mass)*c1.velocity.x +  
                  (2*c2.mass)/(c1.mass+c2.mass)*c2.velocity.x;
  float v2FinalX = (c2.mass-c1.mass)/(c1.mass + c2.mass)*c2.velocity.x + 
                   (2*c1.mass)/(c1.mass+c2.mass)*c1.velocity.x;
  c1.velocity.x = v1FinalX;
  c2.velocity.x = v2FinalX;
}

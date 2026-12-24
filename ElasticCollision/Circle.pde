public class Circle {
  PVector pos;
  PVector velocity;
  color col;
  float mass;
  float radius;


  public Circle(PVector velocity, PVector initialPos, color col, float mass) {
    this.pos = initialPos;
    this.velocity = velocity;
    this.col = col;
    this.mass = mass;
    this.radius = sqrt(mass)*20;
  }
  
  void update() {
    pos.x += velocity.x;
    pos.y += velocity.y;
  }
  
  void render() {
    fill(col);
    textAlign(CENTER);
    circle(pos.x, pos.y, radius*2);
    fill(0xFFFFFFFF);
    textSize(24);
    text(nf(mass), pos.x, pos.y);
  }
}

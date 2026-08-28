enum AnimPhase {
  TITLEBOX,
  TITLE,
  TITLE_FADE,
  TO_SQUARE,
  TO_DIAMOND,
  DIAGRAM_OUTER,
};

int fps = 24;
// color c = color(255, 198, 0, 255);
color lightGray = 150; 

AnimPhase phase;
String introMessage;
Timer titleBoxTimer = new Timer(2*fps);
Timer titleTimer = new Timer(2*fps);
Timer titleFadeTimer = new Timer(2*fps);
Timer tosquareTimer = new Timer(2*fps);
Timer toDiamondTimer = new Timer(1*fps);
Timer diagramOuterTimer = new Timer(1*fps);
Box titleBox;
Box square;
//Box bridgeDiamond;
// PShape circuitOuterLines;
PShape diamond;
Box circuitLines;


void setup() {
  size(16*60, 9*60);
  introMessage = "Wheatstone Bridge";
  titleBox = new Box(width*0.1, width - width*0.1, height*0.33, height*0.66);
  phase = AnimPhase.TITLEBOX;
}

void draw() {
  background(0xFF151515);
  // setStroke(color(255, 198, 0, 255));
   stroke(255, 198, 0, 255);
   strokeWeight(4);
  switch (phase) {
    case TITLEBOX: {
      if (titleBoxTimer.status == TimerStatus.DONE) {
        phase = AnimPhase.TITLE;
      }
      
      float t = easeInOutCubic(titleBoxTimer.getPercentElapsed());
      float x = lerp(titleBox.x1, titleBox.x2, t);
      float y = lerp(titleBox.y1, titleBox.y2, t);
      
      fill(lightGray);
      rect(titleBox.x1, titleBox.y2, x - titleBox.x1, titleBox.y1 - y);
      
      titleBoxTimer.update();
    } break;
    
    case TITLE: {
      if (titleTimer.status == TimerStatus.DONE) {
        phase = AnimPhase.TITLE_FADE;
      }
      
      float t = titleTimer.getPercentElapsed();
      float boxWidth = titleBox.x2 - titleBox.x1;
      float boxHeight = titleBox.y1 - titleBox.y2;
      
      fill(lightGray);
      rect(titleBox.x1, titleBox.y2, boxWidth, boxHeight);
      fill(255, 198, 0);
      textAlign(CENTER);
      writeText(introMessage, titleBox.x1 + boxWidth*0.1 + textWidth(introMessage)*0.5, titleBox.y2 + boxHeight*0.5, t, 72);
      
      titleTimer.update();
    } break;
    
    case TITLE_FADE: {
      
      if (titleFadeTimer.status == TimerStatus.DONE) {
         phase = AnimPhase.TO_SQUARE;
      }
      
      float t = titleFadeTimer.getPercentElapsed();
      float boxWidth = titleBox.x2 - titleBox.x1;
      float boxHeight = titleBox.y2 - titleBox.y1;

      fill(lightGray);
      rect(titleBox.x1, titleBox.y1, boxWidth, boxHeight);
      float alpha = 255*(1.0-t);
      
      fill(255, 198, 0, alpha);
      textAlign(CENTER);
      text(introMessage, titleBox.x1 + boxWidth*0.1 + textWidth(introMessage)*0.5, titleBox.y2 - boxHeight*0.5);
         
      titleFadeTimer.update();
    } break;
    
    case TO_SQUARE: {
      if (tosquareTimer.status == TimerStatus.NOT) {
        float boxHeight = titleBox.y2 - titleBox.y1;
        float centerX = lerp(titleBox.x1, titleBox.x2, 0.5);
        square = new Box(centerX - boxHeight * 0.5, centerX + boxHeight * 0.5, titleBox.y1, titleBox.y2);
      }
      
      if (tosquareTimer.status == TimerStatus.DONE) {
        phase = AnimPhase.TO_DIAMOND; //<>//
      }
      
      float t = tosquareTimer.getPercentElapsed();
      float x1 = lerp(titleBox.x1, square.x1, t);
      float x2 = lerp(titleBox.x2, square.x2, t);
      
      fill(lightGray);
      rect(x1, square.y1, x2 - x1, square.y2 - square.y1);
      
      tosquareTimer.update();
    } break;
    
    case TO_DIAMOND: {
      if (toDiamondTimer.status == TimerStatus.NOT) {
        float boxWidth = square.x2 - square.x1;
        diamond = makeDiamond(boxWidth);
      } else if (toDiamondTimer.status == TimerStatus.DONE) { //<>//
           phase = AnimPhase.DIAGRAM_OUTER;
      } 

      float t = toDiamondTimer.getPercentElapsed();
      pushMatrix();
      translate(width/2, height/2);
      rotate(-t * PI/4);
      
      shape(diamond);
      popMatrix();
      
      toDiamondTimer.update();
    } break;
    
    case DIAGRAM_OUTER: {
    if (diagramOuterTimer.status == TimerStatus.NOT) {
      pushMatrix();
      translate(width/2, height/2);
      
      PVector top = rotatePoint(diamond.getVertex(1), -PI/4);
       PVector bot = rotatePoint(diamond.getVertex(3), -PI/4);
      float boxWidth = square.x2 - square.x1;
      // https://www.youtube.com/watch
      // hyp is diagonal of the diamond
      float hyp = sqrt(2)*boxWidth;
      circuitLines = new Box();
      circuitLines.x1 = top.x-1.5*hyp;
      circuitLines.y1 = top.y-50;
      circuitLines.x2 = top.x;
      circuitLines.y2 = bot.y + 50;
      // rect(top.x-1.5*hyp, top.y-50, 1.5*hyp, hyp+2*50);
      popMatrix();
    }else if (diagramOuterTimer.status == TimerStatus.DONE) {
          noLoop();
      }
      
      pushMatrix();
      translate(width/2, height/2);
      float t = diagramOuterTimer.getPercentElapsed();
      float x = lerp(circuitLines.x1, circuitLines.x2, t);
      float y = lerp(circuitLines.y1, circuitLines.y2, t);
      rect(circuitLines.x1, circuitLines.y1, x - circuitLines.x1, y - circuitLines.y1);
      rotate(PI/4);
      shape(diamond);
      popMatrix();
      
      diagramOuterTimer.update();
    } break;
    
    default: break;
  }
  
  // saveFrame("output/#####-frame.png");
}

// https://en.wikipedia.org/wiki/Rotation_matrix
PVector rotatePoint(PVector p, float theta) {
  PVector p2 = new PVector();
  
  p2.x = p.x * cos(theta) - p.y * sin(theta);
  p2.y = p.x * sin(theta) + p.y * cos(theta);
  
  return p2;
}

PShape makeDiamond(float boxWidth) {
  PShape diamond = createShape();
  float halfBoxWidth = boxWidth * 0.5;
  pushMatrix();
  translate(width/2, height/2);
  rotate(PI/4);
  diamond.beginShape();
  
  diamond.vertex(-halfBoxWidth, -halfBoxWidth);
  diamond.vertex(halfBoxWidth, -halfBoxWidth);
  diamond.vertex(halfBoxWidth, halfBoxWidth);
  diamond.vertex(-halfBoxWidth, halfBoxWidth);
  
  diamond.endShape(CLOSE);
  popMatrix();
  
  return diamond;
}

void writeText(String message, float x, float y, float t, int fontsize) {
  int curr = (int) (message.length() * t);
  String tweenMessage = message.substring(0, curr);
  textSize(fontsize);
  text(tweenMessage, x, y);
}

class Box {
  public float x1, x2, y1, y2;
  
  public Box(float x1, float x2, float y1, float y2) {
    this.x1 = x1;
    this.x2 = x2;
    this.y1 = y1;
    this.y2 = y2;
  }
  
  public Box() {
    this(0.0, 0.0, 0.0, 0.0);
  }
}

// https://easings.net/#easeInOutCubic
float easeInOutCubic(float t) {
  return t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2;
}

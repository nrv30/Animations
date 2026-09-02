enum AnimPhase {
  TITLEBOX,
  TITLE,
  TITLE_FADE,
  TO_SQUARE,
  TO_DIAMOND,
  DIAGRAM_OUTER,
  RESISTORS,
  RULE1,
  JUNCTIONS,
  JUNC_FADE,
};

int fps = 24;
// color c = color(255, 198, 0, 255);
color lightGray = 150; 
color yellow = color(255, 198, 0, 255);
color lightBlue = #70ACE1;

AnimPhase phase;
String introMessage;
Timer titleBoxTimer = new Timer(2*fps);
Timer titleTimer = new Timer(2*fps);
Timer titleFadeTimer = new Timer(2*fps);
Timer tosquareTimer = new Timer(2*fps);
Timer toDiamondTimer = new Timer(1*fps);
Timer diagramOuterTimer = new Timer(2*fps);
Timer resistorsTimer = new Timer(1*fps);
Timer rule1Timer = new Timer(1*fps);
Timer juncTimer = new Timer(2*fps);
Timer juncFadeTimer = new Timer(2*fps);

Box titleBox;
Box square;
//Box bridgeDiamond;
// PShape circuitOuterLines;
PShape diamond;
Box outerWires;


void setup() {
  size(16*60, 9*60);
  introMessage = "Wheatstone Bridge";
  titleBox = new Box(width*0.1, width - width*0.1, height*0.33, height*0.66);
  phase = AnimPhase.TITLEBOX;
}

void draw() {
  background(0xFF151515);
  // setStroke(color(255, 198, 0, 255));
   stroke(yellow);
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
        phase = AnimPhase.TO_DIAMOND;
      }
      
      float t = easeInOutCubic(tosquareTimer.getPercentElapsed());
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
      } else if (toDiamondTimer.status == TimerStatus.DONE) {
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
      outerWires = new Box();
      outerWires.x1 = top.x-1.5*hyp;
      outerWires.y1 = top.y-50;
      outerWires.x2 = top.x;
      outerWires.y2 = bot.y + 50;
      // rect(top.x-1.5*hyp, top.y-50, 1.5*hyp, hyp+2*50);
      popMatrix();
    }else if (diagramOuterTimer.status == TimerStatus.DONE) {
          phase = AnimPhase.RESISTORS;
          //noLoop();
      }
      
      pushMatrix();
      translate(width/2, height/2);
      float t = easeInOutCubic(diagramOuterTimer.getPercentElapsed());
      float x = lerp(outerWires.x1, outerWires.x2, t);
      float y = lerp(outerWires.y1, outerWires.y2, t);
      rect(outerWires.x1, outerWires.y1, x - outerWires.x1, y - outerWires.y1);
      rotate(PI/4);
      shape(diamond);
      popMatrix();
      
      diagramOuterTimer.update();
    } break;
    
    case RESISTORS: {
      if (resistorsTimer.status == TimerStatus.DONE) {
        // noLoop();
        phase = AnimPhase.RULE1;
      }
      
      float t = resistorsTimer.getPercentElapsed();
      drawCircuit(diamond, outerWires, t);
      
      resistorsTimer.update();
    } break;
    
    case RULE1: {
      if (rule1Timer.status == TimerStatus.DONE) {
          // noLoop();
          phase = AnimPhase.JUNCTIONS;
      }
      
      float t = rule1Timer.getPercentElapsed();
      String eq = "ΣI_in = ΣI_out";
      writeText(eq, width*0.80, height*0.33, t, 24);
      drawCircuit(diamond, outerWires, 1.0);
      
      rule1Timer.update();
    } break;
    
    case JUNCTIONS: {
      if (juncTimer.status == TimerStatus.DONE) {
        phase = AnimPhase.JUNC_FADE;
      }
      
      float t = juncTimer.getPercentElapsed();
      drawCircuit(diamond, outerWires, 1.0);
      String eq = "ΣI_in = ΣI_out";
      writeText(eq, width*0.80, height*0.33, 1.0, 24);
      circleJunctions(diamond, t, true);
      
      juncTimer.update();
    } break;
    
    case JUNC_FADE: {
      if (juncFadeTimer.status == TimerStatus.DONE) {
        noLoop();
      }
      
      float t = juncFadeTimer.getPercentElapsed();
      t = 1 - t;
      
      drawCircuit(diamond, outerWires, 1.0);
      circleJunctions(diamond, t, false);
      
      pushStyle();
      fill(lightGray, t*255);
      String eq = "ΣI_in = ΣI_out";
      text(eq, width*0.80, height*0.33);
      popStyle();
      juncFadeTimer.update();
    }
    
    default: break;
  }
  
  // saveFrame("output/#####-frame.png");
}

//void revCircleHunctions(PShape diamond, float t) {
//  pushStyle();
//  fill(0xFFFF0000);
//  pushMatrix();
//  translate(width/2, height/2);
//  rotate(PI/4);
//  float theta = TWO_PI * t;
//  for (int i = 0; i < diamond.getVertexCount(); ++i) {
//    PVector vert = diamond.getVertex(i);
//    arc(vert.x, vert.y, 25, 25, 0, theta, OPEN);
//  }
//  popMatrix();
//  popStyle();
//}

void circleJunctions(PShape diamond, float t, boolean flag) {
  //if (flag)
  //  t = 1 - t;
  pushStyle();
  fill(0xFFFF0000);
  pushMatrix();
  translate(width/2, height/2);
  rotate(PI/4);
  float theta = TWO_PI * t;
  for (int i = 0; i < diamond.getVertexCount(); ++i) {
    PVector vert = diamond.getVertex(i);
    if (flag)
      arc(vert.x, vert.y, 25, 25, 0, theta, OPEN);
    else
      arc(vert.x, vert.y, 25, 25, 0, theta, OPEN);
  }
  popMatrix();
  popStyle();
}

void drawCircuit(PShape diamond, Box outerWires, float t) {
  pushStyle();
  float longSide = (diamond.getVertex(0).y - diamond.getVertex(3).y) * 0.33; //<>//
  float shortSide = longSide*0.33;
  
  // draw the resistors around the diamond
  pushMatrix();
  translate(width/2, height/2); 
  rect(outerWires.x1, outerWires.y1, outerWires.x2 - outerWires.x1, outerWires.y2 - outerWires.y1);
  
  // draw lines the terminals of the battery
  float termX = outerWires.x1;
  float termY = lerp(outerWires.y1, outerWires.y2, 0.5);
  strokeWeight(6);
  float yPad = 10;
  float xOffset = 50;
  line(termX - xOffset, termY - yPad, lerp(termX - xOffset, termX + xOffset, t), termY - yPad);
  line(termX - xOffset*0.5, termY + yPad, lerp(termX - xOffset*0.5, termX + xOffset*0.5, t), termY + yPad);
  popStyle();
  
  pushStyle();
  rotate(PI/4);
  stroke(lightBlue);
  shape(diamond);

  // draw the resistors outside the circuit
  for (int i = 0; i < diamond.getVertexCount(); ++i) {
    int nextIdx = (i + 1)  == diamond.getVertexCount() ? 0 : i + 1; 
        
    PVector curr = diamond.getVertex(i);
    PVector next = diamond.getVertex(nextIdx);
    
    // they're vertical, draw lengthwise
    if(curr.x == next.x) {
      float x = curr.x;
      float y = lerp(curr.y, next.y, 0.5);
      rect(x - shortSide*0.5, y-longSide*0.5, lerp(0, shortSide, t), lerp(0, longSide, t));
      //pushStyle();
      //fill(0xFF000000);
      //textSize(14);
      //text( "label", x, y);
      //popStyle();
    // draw widthwise
    } else {
      float x = lerp(curr.x, next.x, 0.5);
      float y = curr.y;
      rect(x - longSide*0.5, y-shortSide*0.5, lerp(0, longSide, t), lerp(0, shortSide, t));
      //pushStyle();
      //fill(0xFF000000);
      //textSize(14);
      //text( "label", x, y);
      //popStyle();    
    }
  }
  
  // draw the middle wire & resistor
  stroke(yellow);
  PVector p1 = diamond.getVertex(3);
  PVector p2 = diamond.getVertex(1);
  line(p1.x, p1.y, p2.x, p2.y);
  float x = lerp(p1.x, p2.x, 0.5);
  float y = lerp(p1.y, p2.y, 0.5);
  stroke(lightBlue);
  pushMatrix();
  rotate(-PI/4);
  rect(x - longSide*0.5, y-shortSide*0.5, lerp(0, longSide, t), lerp(0, shortSide, t));
  //pushStyle();
  //fill(0xFF000000);
  //textSize(14);
  //text( "label", x, y);
  //popStyle();  
  popMatrix();
  
  popStyle();
  popMatrix();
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

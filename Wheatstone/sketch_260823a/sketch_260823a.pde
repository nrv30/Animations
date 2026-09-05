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
  ZOOM,
  ZOOM_DETAILS,
  SIM,
};

int fps = 24;
color lightGray = 150; 
color yellow = color(255, 198, 0, 255);
color lightBlue = #70ACE1;
color red = color(255, 0, 0);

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
Timer zoomTimer = new Timer(3*fps);
Timer zoomDetailsTimer = new Timer(1*fps);
Timer simTimer = new Timer(8*fps);

Box titleBox;
Box square;
Box outerWires;

PShape diamond;
PShape diamondZoomed;

void setup() {
  size(16*60, 9*60);
  introMessage = "Wheatstone Bridge";
  titleBox = new Box(width*0.1, width - width*0.1, height*0.33, height*0.66);
  phase = AnimPhase.TITLEBOX;
}

void draw() {
  background(0xFF151515);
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
      popMatrix();
    }else if (diagramOuterTimer.status == TimerStatus.DONE) {
          phase = AnimPhase.RESISTORS;
      }
      
      pushMatrix();
      translate(width/2, height/2);
      float t = easeInOutCubic(diagramOuterTimer.getPercentElapsed());
      float x = lerp(outerWires.x1, outerWires.x2, t);
      float y = lerp(outerWires.y1, outerWires.y2, t);
      rect(outerWires.x1, outerWires.y1, x - outerWires.x1, y - outerWires.y1);
      rotate(-PI/4);
      shape(diamond);
      popMatrix();
      
      diagramOuterTimer.update();
    } break;
    
    case RESISTORS: {
      if (resistorsTimer.status == TimerStatus.DONE) {
        phase = AnimPhase.RULE1;
      }
      
      float t = resistorsTimer.getPercentElapsed();
      drawCircuit(diamond, outerWires, t, red);
      
      resistorsTimer.update();
    } break;
    
    case RULE1: {
      if (rule1Timer.status == TimerStatus.DONE) {
          phase = AnimPhase.JUNCTIONS;
      }
      
      float t = rule1Timer.getPercentElapsed();
      
      String eq = "ΣI_in = ΣI_out";
      writeText(eq, width*0.85, height*0.5, t, 32);
      drawCircuit(diamond, outerWires, 1.0, red);
      
      rule1Timer.update();
    } break;
    
    case JUNCTIONS: {
      if (juncTimer.status == TimerStatus.DONE) {
        phase = AnimPhase.JUNC_FADE;
      }
      
      float t = juncTimer.getPercentElapsed();
      
      drawCircuit(diamond, outerWires, 1.0, red);
      String eq = "ΣI_in = ΣI_out";
      text(eq, width*0.85, height*0.5);
      circleJunctions(diamond, t, true);
      
      juncTimer.update();
    } break;
    
    case JUNC_FADE: {
      if (juncFadeTimer.status == TimerStatus.DONE) {
        phase = AnimPhase.ZOOM;
      }
      
      float t = juncFadeTimer.getPercentElapsed();
      t = 1 - t;
      
      drawCircuit(diamond, outerWires, 1.0, red);
      circleJunctions(diamond, t, false);
      
      pushStyle();
      fill(lightGray, t*255);
      textSize(32);
      String eq = "ΣI_in = ΣI_out";
      text(eq, width*0.85, height*0.5);
      popStyle();
      
      juncFadeTimer.update();
    } break;
    
    case ZOOM: {
      if (zoomTimer.status == TimerStatus.NOT) {
        diamondZoomed = makeDiamond((diamond.getVertex(1).x - diamond.getVertex(0).x)*1.5); //<>//
      } else if (zoomTimer.status == TimerStatus.DONE) {
        phase = AnimPhase.ZOOM_DETAILS;
      }
      
      float t = easeInOutCubic(zoomTimer.getPercentElapsed());
      
      pushMatrix();
      translate(width/2, height/2);
      float xOffset = lerp(0, 200, t);
      translate(-xOffset, 0);
      rotate(-PI/4);
      
      beginShape();
      
      for (int i = 0; i < diamond.getVertexCount(); ++i) {
        PVector v1 = diamond.getVertex(i);
        PVector v2 = diamondZoomed.getVertex(i);
        vertex(lerp(v1.x, v2. x, t), lerp(v1.y, v2.y, t));
      }
      
      endShape(CLOSE);
                  
      popMatrix();
      
      zoomTimer.update();
    } break;
    
    case ZOOM_DETAILS: {
      if (zoomDetailsTimer.status == TimerStatus.DONE) {
        // phase = AnimPhase.SIM;
        noLoop();
      }
      
      float t = zoomDetailsTimer.getPercentElapsed();
      
      pushMatrix();
      translate(width/2-200, height/2);
      
      pushMatrix();
      rotate(-PI/4);
      shape(diamondZoomed);
      
      float longSide = (diamondZoomed.getVertex(0).y - diamondZoomed.getVertex(3).y) * 0.33;
      //float shortSide = longSide*0.33;
      drawBridgeResistors(diamondZoomed, t, red);

      popMatrix();
      
      stroke(yellow);
      // this is the distance from the tips of the diamond to the edges of the screen
      float I_tot = (height - sqrt(2)*longSide)/2;
      PVector top = rotatePoint(diamondZoomed.getVertex(1), -PI/4);
      PVector bot = rotatePoint(diamondZoomed.getVertex(3), -PI/4);
      line(top.x, top.y, top.x, lerp(top.y, -I_tot, t));
      line(bot.x, bot.y, bot.x, lerp(bot.y, I_tot, t));
      
      popMatrix();
      
      zoomDetailsTimer.update();
    } break;
    
    case SIM: {
      if (simTimer.status == TimerStatus.DONE) {
        noLoop();
      }
      
      
      simTimer.update();
    } break;
    
    default: break;
  }
  
  // saveFrame("output/" + phase.toString() + "/###-frame.tga");
}

void circleJunctions(PShape diamond, float t, boolean flag) {
  pushStyle();
  fill(0xFFFF0000);
  pushMatrix();
  translate(width/2, height/2);
  rotate(-PI/4);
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

void drawCircuit(PShape diamond, Box outerWires, float t, color labelColor) {
  pushStyle();
  pushMatrix();
  translate(width/2, height/2); 
  rect(outerWires.x1, outerWires.y1, outerWires.x2 - outerWires.x1, outerWires.y2 - outerWires.y1);
  
  // draw lines the terminals of the battery
  float middleWire = lerp(outerWires.y1, outerWires.y2, 0.5);
  float termX = outerWires.x1;
  float termY = middleWire - 150;
  strokeWeight(6);
  float yPad = 10;
  float xOffset = 50;
  line(termX - xOffset, termY - yPad, lerp(termX - xOffset, termX + xOffset, t), termY - yPad);
  line(termX - xOffset*0.5, termY + yPad, lerp(termX - xOffset*0.5, termX + xOffset*0.5, t), termY + yPad);
  popStyle();

  // draw the non-bridge resistor
  pushStyle();
  stroke(lightBlue);
  fill(lightGray);
  float longSide = (diamond.getVertex(0).y - diamond.getVertex(3).y) * 0.33;
  float shortSide = longSide*0.33;
  float rX = outerWires.x1 - shortSide*0.5;
  float rY = middleWire + 150;
  rect(rX, rY, lerp(0, shortSide, t), lerp(0, longSide, t));
  popStyle();
  
  rotate(-PI/4);
  shape(diamond);
  drawBridgeResistors(diamond, t, labelColor);
  popMatrix();
}

void drawBridgeResistors(PShape circuit, float t, color labelColor) {
  pushStyle();
  
  float sideLength = circuit.getVertex(0).y - circuit.getVertex(3).y;
  float longSide = sideLength * 0.33;
  float shortSide = longSide*0.33;
  stroke(lightBlue);
  for (int i = 0; i < circuit.getVertexCount(); ++i) {
    int nextIdx = (i + 1)  == circuit.getVertexCount() ? 0 : i + 1; 
        
    PVector curr = circuit.getVertex(i);
    PVector next = circuit.getVertex(nextIdx);
    
    String label = getLabel(i);
    
    // they're vertical, draw lengthwise
    if(curr.x == next.x) {
      float x = curr.x;
      float y = lerp(curr.y, next.y, 0.5);
      rect(x - shortSide*0.5, y-longSide*0.5, lerp(0, shortSide, t), lerp(0, longSide, t));
      labelBridgeResistor(x, y, labelColor, t, label);
    } else {
      float x = lerp(curr.x, next.x, 0.5);
      float y = curr.y;
      rect(x - longSide*0.5, y-shortSide*0.5, lerp(0, longSide, t), lerp(0, shortSide, t));
      labelBridgeResistor(x, y, labelColor, t, label);
    }
  }
  
  
  // draw the middle wire
  stroke(yellow);
  PVector p1 = circuit.getVertex(0);
  PVector p2 = circuit.getVertex(2);
  line(p1.x, p1.y, p2.x, p2.y);
  float x = lerp(p1.x, p2.x, 0.5);
  float y = lerp(p1.y, p2.y, 0.5);
  stroke(lightBlue);
  
  // draw middle resistor
  pushMatrix();
  rotate(-PI/4);
  rect(x - shortSide*0.5, y-longSide*0.5, lerp(0, shortSide, t), lerp(0, longSide, t));

  // draw the label for middle resistor
  fill(labelColor, 200*t);
  textSize(24);
  pushMatrix();
  rotate(PI/2);
  text("I_5 = 5 Ω", x, y - 45);
  popMatrix();

  popMatrix();
  popStyle();
}

String getLabel(int i) {
  switch(i) {
    case 0: {
      return "R_1 = 15 Ω";
    }
    
    case 1: {
     return "R_2 = 10 Ω";
    }
    
    case 2: {
      return "R_4 = 15 Ω";
    }
    
    case 3: {
      return "R_3 = 10 Ω";
    }
    default: {
      return "error";
    }
  }
}

void labelBridgeResistor(float x, float y, color c, float t, String label) {
  pushMatrix();
  // un-rotate in screen space
  // because it draws the text at an angle otherwise
  rotate(PI/4);
  pushStyle();
  
  PVector p = rotatePoint(new PVector(x, y), -PI/4);
  float theta = atan2(p.y, p.x);
  PVector spacing = new PVector();
  spacing.x = 45*cos(theta);
  spacing.y = 45*sin(theta);
  p.add(spacing);
  
  textSize(24);
  if (p.x < 0) {
    textAlign(RIGHT);
  } else {
    textAlign(LEFT);
  }
  fill(c, 200*t);
  text(label, p.x, p.y);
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

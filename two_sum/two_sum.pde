enum animState {
  CURVE,
  ANS,
  MAP,
  CONST;
}

int fps = 24;
color backColor = color(240, 240, 240);
animState state;

int framesPerElement;
int pos;
int target = 13;
int[] arr;
int [] idxs;
Timer curveTimer;
Timer[] timers;

Timer mapTimer;

Timer ansTimer;
Timer constTimer;

void setup() {
  frameRate(fps);
  size(9*30, 16*30, P2D);
  arr = new int[] {2,7,11,15};
  idxs = new int[] {0, 1, 2, 3};
  curveTimer = new Timer(6*fps);
  timers = new Timer[arr.length]; 
  framesPerElement = curveTimer.maxFrames / arr.length;
  pos = 0;
  state = animState.CURVE;
  
  mapTimer = new Timer(2*fps);
  ansTimer = new Timer(4 * fps);
  constTimer = new Timer(2 * fps);
}

void draw() {
  background(150);
  if (state == animState.CURVE) {
    if (curveTimer.update() == TimerStatus.DONE) {
       state = animState.ANS;
    }
    updateTimers();
    
    fill(0xFF000000);
    textSize(18);
    text("Target: ", width*0.75, height*0.2);
    text("13", width*0.87, height*0.2);
    float xPad = width*0.10;
    displayArr(arr, xPad, height / 2, width - xPad, pos);
    int elapsedFrames = curveTimer.getFramesElapsed();
    if (elapsedFrames > 0 && elapsedFrames % framesPerElement == 0) {
      timers[pos] = new Timer(fps / 2);
      ++pos;
    }

  } else if (state == animState.MAP){
    if (mapTimer.update() == TimerStatus.DONE) {
      mapTimer.status = TimerStatus.DONE;
    }
    float xPad = width*0.10;
    float t = mapTimer.getPercentElapsed();
    float y = lerp(height / 2, height / 2 - 54, t);
    displayArr(arr, xPad, y, width - xPad, 0);
    displayArr(idxs, xPad, height / 2, lerp(xPad, width - xPad, t), 0);
    
    if (mapTimer.status == TimerStatus.DONE) {
      state = animState.CONST;
    }
  } else if (state == animState.ANS) {
    if (ansTimer.update() == TimerStatus.DONE) {
      ansTimer.status = TimerStatus.DONE;
    }
    float xPad = width*0.10;
    displayArr(arr, xPad, height / 2, width - xPad, 0);
    
    
    textSize(18);
    String eq = "13 - 2 = 11";
    float eqWidth = textWidth(eq);
    float t = ansTimer.getPercentElapsed();
    float x = lerp(width*0.87, width*0.5 - eqWidth*0.5 + textWidth("13")*0.5, t);
    float y = lerp(height*0.2, height*0.33, t);
    float alpha = lerp(0, 255, t);
    fill(color(0, 0, 0, 1 - alpha));
    text("13", x, y);
    fill(color(0, 0, 0, alpha));
    text(eq, width*0.5, height*0.33);
    if (ansTimer.status == TimerStatus.DONE) {
      state = animState.MAP;
    }
  } else if (state == animState.CONST) {
    if (constTimer.update() == TimerStatus.DONE) {
      constTimer.status = TimerStatus.DONE;
    }
    float t = constTimer.getPercentElapsed();
    float xPad = width*0.10;
    float elemBoxWidth = 54;
    float y1 = height * 0.5;
    float y2 = y1 - elemBoxWidth;
    float y3 = y2 - elemBoxWidth*0.5;
    float x2 = xPad + 2 * elemBoxWidth;
    displayArr(arr, xPad, y2, width - xPad, 0);
    displayArr(idxs, xPad, y1, width - xPad, 0);
    noStroke();
    fill(color(255, 0, 0, t*50));
    rect(x2, y3, elemBoxWidth, elemBoxWidth*2);
    stroke(0xFF000000);
    noFill();
    float t2 = min(t*2, 1.0); //<>//
    float x3 = lerp(xPad + elemBoxWidth * 0.5, x2 + elemBoxWidth * 0.5, t2);
    float bezRad = 54;
    bezier(xPad + elemBoxWidth * 0.5, y3, xPad + elemBoxWidth * 0.5, y2 - bezRad, x3, y2 - bezRad, x3, y3);
    if (constTimer.status == TimerStatus.DONE) {
      noLoop();
    }
  }
  saveFrame("Output/##.tga");
}

void displayArr(int[] arr, float x1, float y1, float x2, int posLocal) {
  float arrBoxLength = x2 - x1;
  float elemBoxWidth = arrBoxLength / arr.length;
  y1 -= elemBoxWidth / 2; 
  strokeWeight(2);
  stroke(0x00000000);
  fill(color(200, 122, 255, 255));
  rect(x1, y1, arrBoxLength, elemBoxWidth);  
  textSize(14);
  noFill();
  textAlign(CENTER, CENTER);
  float linpos = x1+elemBoxWidth;
  
  float y2 = y1+elemBoxWidth;
  float baseBezRad = 10;
  
  for (int i = 0; i < arr.length-1; i++, linpos+=elemBoxWidth) {
    fill(0x000000);
    text(nf(arr[i]), linpos-elemBoxWidth, y1, elemBoxWidth, elemBoxWidth);
    line(linpos, y1, linpos, y1+elemBoxWidth);
    if (i != 0 && posLocal >= i) {
      noFill();
      float t = timers[i - 1].getPercentElapsed();
      float bezRad = (baseBezRad + i * baseBezRad) * t;
      float dx = lerp(x1 + elemBoxWidth / 2, x1 + linpos - elemBoxWidth, t);
      bezier(x1 + elemBoxWidth / 2, y2, x1 + elemBoxWidth / 2, y2 + bezRad, dx, y2 + bezRad, dx, y2);
      if (t < 1) {
        fill(255, 0, 0, 50);
        rect(x1 + i * elemBoxWidth, y1, elemBoxWidth, elemBoxWidth);
      }
    }
  }
  fill(0x000000);
  int i = arr.length - 1;
  text(nf(arr[i]), linpos-elemBoxWidth, y1, elemBoxWidth, elemBoxWidth);
  line(linpos, y1, linpos, y1+elemBoxWidth);
  if (posLocal >= i) {
    noFill();
    float t = timers[i - 1].getPercentElapsed();
    float bezRad = (baseBezRad + i * baseBezRad) * t;
    float dx = lerp(x1 + elemBoxWidth / 2, x1 + linpos - elemBoxWidth, t);
    bezier(x1 + elemBoxWidth / 2, y2, x1 + elemBoxWidth / 2, y2 + bezRad, dx, y2 + bezRad, dx, y2);
    if (t < 1) {
      fill(255, 0, 0, 50);
      rect(x1 + i * elemBoxWidth, y1, elemBoxWidth, elemBoxWidth);
    }
  }
}
  
void updateTimers() {
  for (int i = 0; i < timers.length; ++i) {
    if (timers[i] == null) break;
    if (timers[i].status != TimerStatus.DONE) {
      if (timers[i].update() == TimerStatus.DONE) {
        timers[i].status = TimerStatus.DONE;
      }
    }
  }
}

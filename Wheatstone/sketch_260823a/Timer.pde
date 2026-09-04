public enum TimerStatus {
  ACTIVE,
  DONE,
  NOT,
  ;
}

class Timer {

  private int maxFrames;
  private int framesElapsed;
  private TimerStatus status;
  
  public Timer(int maxFrames) {
    this.maxFrames = maxFrames;
    framesElapsed = 0;
    status = TimerStatus.NOT;
  }
  
  public void update() {
    framesElapsed++;
    if (framesElapsed == maxFrames) {
      status = TimerStatus.DONE;
    }
    else {
      status = TimerStatus.ACTIVE;
    }
  }
  
  //public TimerStatus updateAndRestart() {
  //  if (update() == TimerStatus.DONE) {
  //    cleanTimer();
  //    return TimerStatus.DONE;
  //  } else {
  //    // println("Reached nothing branch");
  //    return TimerStatus.ACTIVE;
  //  }
  //}
  
  public float getPercentElapsed() {
    return min((float)framesElapsed / maxFrames, 1.0);
  }
  
  public int getFramesElapsed() {
    return framesElapsed;
  }
  
  public void cleanTimer() {
    framesElapsed = 0;
  }
  
  public TimerStatus getStatus() {
    return status;
  }
}

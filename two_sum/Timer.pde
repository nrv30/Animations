public enum TimerStatus {
  DONE,
  ACTIVE;
}

class Timer {

  private int maxFrames;
  private int framesElapsed;
  public TimerStatus status;
  
  public Timer(int maxFrames) {
    this.maxFrames = maxFrames;
    framesElapsed = 0;
  }
  
  public TimerStatus update() {
    framesElapsed++;
    if (framesElapsed == maxFrames) {
      return TimerStatus.DONE;
    }
    else {
      return TimerStatus.ACTIVE;
    }
  }
  
  public TimerStatus updateAndRestart() {
    if (update() == TimerStatus.DONE) {
      cleanTimer();
      return TimerStatus.DONE;
    } else {
      // println("Reached nothing branch");
      return TimerStatus.ACTIVE;
    }
  }
  
  public float getPercentElapsed() {
    return (float)framesElapsed / maxFrames;
  }
  
  public int getFramesElapsed() {
    return framesElapsed;
  }
  
  public void cleanTimer() {
    framesElapsed = 0;
  }
}

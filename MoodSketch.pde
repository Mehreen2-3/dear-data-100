
ArrayList<MoodObservation> observations = new ArrayList<MoodObservation>();

int totalDays = 1;

final float plotLeft = 55;
final float plotRight = 520;
final float plotTop = 165;
final float plotBottom = 455;

void setup() {
  size(800, 540);

  Table moodData = loadTable("mood_data.csv", "header");

  if (moodData == null) {
    println("Could not find mood_data.csv. Check that it is inside the data folder.");
    exit();
    return;
  }

  // Find the number of days represented in the data.
  for (int i = 0; i < moodData.getRowCount(); i++) {
    String dayLabel = moodData.getString(i, "Day");
    String[] dayParts = split(dayLabel, " ");
    int dayNumber = int(dayParts[1]);

    if (dayNumber > totalDays) {
      totalDays = dayNumber;
    }
  }

  // Create one MoodObservation object for every spreadsheet row.
  for (int i = 0; i < moodData.getRowCount(); i++) {
    int intensity = moodData.getInt(i, "Intensity");
    String emotion = moodData.getString(i, "Emotion");
    String dayLabel = moodData.getString(i, "Day");
    String time = moodData.getString(i, "Time");
    String context = moodData.getString(i, "Context");

    String[] dayParts = split(dayLabel, " ");
    int dayNumber = int(dayParts[1]);

    String[] timeParts = split(time, ":");
    int hour = int(timeParts[0]);
    int minute = int(timeParts[1]);

    float timeValue = hour + minute / 60.0;

    // Convert the observation's time and day into a position.
    float x = map(constrain(timeValue, 7, 23), 7, 23, plotLeft, plotRight);

    float y;
    if (totalDays == 1) {
      y = (plotTop + plotBottom) / 2;
    } else {
      y = map(dayNumber, 1, totalDays, plotTop, plotBottom);
    }

    // Small offsets help make overlapping observations easier to see.
    x += (i % 5 - 2) * 2.5;
    y += ((i / 5) % 3 - 1) * 2;

    MoodObservation observation = new MoodObservation(
      i + 1, dayNumber, time, emotion, intensity, context, x, y
    );

    observations.add(observation);
  }
}

void draw() {
  background(250);

  drawHeading();
  drawProgress();
  drawTimeline();
  drawLegend();
  drawIntensityKey();

  // Each object displays its own mood observation.
  MoodObservation hoveredObservation = null;

  for (MoodObservation observation : observations) {
    observation.display();

    if (observation.isHovered()) {
      hoveredObservation = observation;
    }
  }

  if (hoveredObservation != null) {
    hoveredObservation.displayTooltip();
  }
}

void drawHeading() {
  fill(30);
  textSize(24);
  text("100 Moments of Me", 30, 40);

  textSize(13);
  text("Each circle represents one mood observation", 30, 65);
}

void drawProgress() {
  fill(30);
  textSize(14);
  text(observations.size() + " / 100 observations", 30, 95);

  noFill();
  stroke(180);
  rect(30, 108, 200, 12);

  float progress = min(observations.size(), 100) / 100.0;

  fill(60, 180, 100);
  noStroke();
  rect(30, 108, 200 * progress, 12);
}

void drawTimeline() {
  // Horizontal guide lines for each day.
  stroke(225);
  strokeWeight(1);

  for (int day = 1; day <= totalDays; day++) {
    float y;

    if (totalDays == 1) {
      y = (plotTop + plotBottom) / 2;
    } else {
      y = map(day, 1, totalDays, plotTop, plotBottom);
    }

    line(plotLeft, y, plotRight, y);
  }

  // Vertical guide lines for times of day.
  int[] hours = {7, 12, 17, 23};

  for (int hour : hours) {
    float x = map(hour, 7, 23, plotLeft, plotRight);
    line(x, plotTop - 10, x, plotBottom + 10);
  }

  // Time labels.
  fill(30);
  noStroke();
  textSize(12);
  textAlign(CENTER);

  for (int hour : hours) {
    float x = map(hour, 7, 23, plotLeft, plotRight);
    String label = nf(hour, 2) + ":00";
    text(label, x, 505);
  }

  text("Time of day", (plotLeft + plotRight) / 2, 525);

  // Day labels.
  textAlign(LEFT);

  for (int day = 1; day <= totalDays; day++) {
    float y;

    if (totalDays == 1) {
      y = (plotTop + plotBottom) / 2;
    } else {
      y = map(day, 1, totalDays, plotTop, plotBottom);
    }

    text("Day " + day, 5, y + 4);
  }
}

void drawLegend() {
  String[] emotions = {
    "Happy", "Sad", "Stressed", "Calm",
    "Excited", "Tired", "Irritated"
  };

  fill(30);
  textSize(14);
  textAlign(LEFT);
  text("Emotion key", 560, 85);

  for (int i = 0; i < emotions.length; i++) {
    fill(getEmotionColour(emotions[i]));
    noStroke();
    ellipse(570, 110 + i * 28, 15, 15);

    fill(30);
    textSize(12);

    int count = countEmotion(emotions[i]);
    text(emotions[i] + " (" + count + ")", 590, 115 + i * 28);
  }
}

void drawIntensityKey() {
  fill(30);
  textSize(14);
  textAlign(LEFT);
  text("Mood intensity", 560, 340);

  for (int i = 1; i <= 5; i++) {
    int circleSize = i * 5;

    fill(100);
    noStroke();

    float circleY = 365 + (i - 1) * 24;
    ellipse(570, circleY, circleSize, circleSize);

    fill(30);
    textSize(12);
    text("Level " + i, 595, circleY + 5);
  }
}

int countEmotion(String emotion) {
  int count = 0;

  for (MoodObservation observation : observations) {
    if (observation.emotion.equals(emotion)) {
      count++;
    }
  }

  return count;
}

color getEmotionColour(String emotion) {
  if (emotion.equals("Happy")) {
    return color(255, 220, 0);
  } else if (emotion.equals("Sad")) {
    return color(70, 130, 220);
  } else if (emotion.equals("Stressed")) {
    return color(220, 60, 60);
  } else if (emotion.equals("Calm")) {
    return color(60, 180, 100);
  } else if (emotion.equals("Excited")) {
    return color(255, 140, 0);
  } else if (emotion.equals("Tired")) {
    return color(140, 100, 180);
  } else {
    return color(230, 120, 160);
  }
}


// CLASS: stores and displays an individual mood observation.
class MoodObservation {
  int observationNumber;
  int dayNumber;
  String time;
  String emotion;
  int intensity;
  String context;

  float x;
  float y;
  int displaySize;
  color moodColour;

  MoodObservation(
    int observationNumber,
    int dayNumber,
    String time,
    String emotion,
    int intensity,
    String context,
    float x,
    float y
  ) {
    this.observationNumber = observationNumber;
    this.dayNumber = dayNumber;
    this.time = time;
    this.emotion = emotion;
    this.intensity = intensity;
    this.context = context;
    this.x = x;
    this.y = y;

    displaySize = max(12, intensity * 8);
    moodColour = getEmotionColour(emotion);
  }

  // Each object draws its own circle.
  void display() {
    fill(moodColour);
    stroke(255);
    strokeWeight(1);
    ellipse(x, y, displaySize, displaySize);
  }

  // Check whether the mouse is over this observation.
  boolean isHovered() {
    return dist(mouseX, mouseY, x, y) < displaySize / 2 + 3;
  }

  // Show extra information when an observation is selected by hovering.
  void displayTooltip() {
    String firstLine = "Day " + dayNumber + " at " + time;
    String secondLine = emotion + " | Intensity: " + intensity;
    String thirdLine = context;

    float boxWidth = 205;
    float boxHeight = 65;

    float boxX = mouseX + 15;
    float boxY = mouseY + 15;

    if (boxX + boxWidth > width) {
      boxX = mouseX - boxWidth - 15;
    }

    if (boxY + boxHeight > height) {
      boxY = mouseY - boxHeight - 15;
    }

    fill(40);
    noStroke();
    rect(boxX, boxY, boxWidth, boxHeight, 6);

    fill(255);
    textSize(11);
    textAlign(LEFT);

    text(firstLine, boxX + 10, boxY + 16);
    text(secondLine, boxX + 10, boxY + 33);
    text(thirdLine, boxX + 10, boxY + 50);
  }
}

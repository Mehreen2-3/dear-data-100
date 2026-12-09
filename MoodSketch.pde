
ArrayList<MoodObservation> observations = new ArrayList<MoodObservation>();

int totalDays = 1;

// Graph dimensions
final float plotLeft = 105;
final float plotRight = 880;
final float plotTop = 405;
final float plotBottom = 815;

// Colour palette
color backgroundColour = color(250, 247, 243);
color paperColour = color(255, 254, 251);
color burgundy = color(116, 37, 58);
color darkText = color(54, 43, 46);
color mutedText = color(132, 111, 113);
color blush = color(225, 153, 169);
color gridColour = color(232, 222, 220);

// Fonts
PFont titleFont;
PFont italicFont;
PFont bodyFont;
PFont smallFont;

void setup() {
  size(1300, 880);
  smooth(4);

  // Load fonts available on most Windows computers.
  titleFont = createFont("Georgia", 43, true);
  italicFont = createFont("Georgia Italic", 19, true);
  bodyFont = createFont("Segoe UI", 14, true);
  smallFont = createFont("Segoe UI", 12, true);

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

  // Create one object for every observation.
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

    float x = map(constrain(timeValue, 7, 23),
                  7, 23, plotLeft, plotRight);

    float y;

    if (totalDays == 1) {
      y = (plotTop + plotBottom) / 2;
    } else {
      y = map(dayNumber, 1, totalDays, plotTop, plotBottom);
    }

    // Small offsets help separate overlapping observations.
    x += (i % 5 - 2) * 3;
    y += ((i / 5) % 3 - 1) * 2.5;

    MoodObservation observation = new MoodObservation(
      i + 1, dayNumber, time, emotion, intensity, context, x, y
    );

    observations.add(observation);
  }
}

void draw() {
  background(backgroundColour);

  drawHeader();
  drawIntroduction();
  drawProgress();
  drawGraphPaper();
  drawTimeline();
  drawLegend();
  drawIntensityKey();

  // Display every observation.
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

// HEADER: editorial title and decorative details.
void drawHeader() {
  fill(burgundy);
  textFont(titleFont);
  textSize(48);
  textAlign(LEFT);
  text("100 Moments of Me", 55, 100);

  fill(mutedText);
  textFont(italicFont);
  textSize(20);
  text("A visual record of my moods over time", 58, 137);
  textSize(18);
  text("By Mehreen Shaikh", 58,160);

  // Small accent underneath the title.
  stroke(blush);
  strokeWeight(3);
  line(58, 165, 220, 165);

  // Small project label.
  fill(mutedText);
  textFont(smallFont);
  textSize(11);
  textAlign(RIGHT);
  text("PERSONAL DATA VISUALISATION", 1245, 100);

  text("MOOD, TIME & INTENSITY", 1245, 120);

  stroke(gridColour);
  strokeWeight(1);
  line(55, 175, 1245, 175);
}

// INTRODUCTION: explains the purpose behind the 100 moments.
void drawIntroduction() {
  String introduction =
    "Throughout these 100 moments, I wanted to keep track of how I feel during everyday life and understand the emotions that make up my days. We often move from one thing to another without really stopping to think about how certain experiences affect us. Whether it is a stressful day at work, spending time with people I love, or simply having a quiet moment to myself, each experience can bring out a different emotion. By recording these moments, I can look back, recognise patterns in my moods and notice what tends to influence how I feel. This visualisation turns ordinary experiences into something I can explore and reflect on, reminding me that even the most uneventful days are made up of moments worth remembering.";

  fill(darkText);
  textFont(bodyFont);
  textSize(13);
  textLeading(18);
  textAlign(LEFT);

  text(introduction, 55, 205, 890, 285);
}

// Decorative sparkle.
void drawSparkle(float x, float y, float s) {
  pushMatrix();
  translate(x, y);

  noStroke();
  fill(blush);

  beginShape();
  vertex(0, -s);
  vertex(s * 0.22, -s * 0.22);
  vertex(s, 0);
  vertex(s * 0.22, s * 0.22);
  vertex(0, s);
  vertex(-s * 0.22, s * 0.22);
  vertex(-s, 0);
  vertex(-s * 0.22, -s * 0.22);
  endShape(CLOSE);

  popMatrix();
}

// Small decorative bow.
void drawBow(float x, float y) {
  noFill();
  stroke(burgundy);
  strokeWeight(2);

  ellipse(x - 10, y, 19, 15);
  ellipse(x + 10, y, 19, 15);

  line(x, y, x - 8, y + 19);
  line(x, y, x + 8, y + 19);

  noStroke();
  fill(burgundy);
  ellipse(x, y, 7, 7);
}

// PROGRESS: journal-style progress tracker.
void drawProgress() {
  fill(darkText);
  textFont(bodyFont);
  textSize(13);
  textAlign(LEFT);
  text("OBSERVATIONS", 965, 205);

  fill(burgundy);
  textFont(titleFont);
  textSize(27);
  text(nf(observations.size(), 2) + " / 100", 965, 245);

  noStroke();
  fill(235, 222, 221);
  rect(965, 265, 240, 8, 4);

  float progress = min(observations.size(), 100) / 100.0;

  fill(burgundy);
  rect(965, 265, 240 * progress, 8, 4);
}

// MAIN GRAPH BACKGROUND.
void drawGraphPaper() {
  noStroke();
  fill(paperColour);
  rect(35, 300, 890, 570);

  // Fine border.
  stroke(gridColour);
  strokeWeight(1);
  noFill();
  rect(35, 300, 890, 570);

  fill(burgundy);
  textFont(bodyFont);
  textSize(16);
  textAlign(LEFT);
  text("MOOD TIMELINE", 65, 340);

  fill(mutedText);
  textFont(smallFont);
  textSize(12);
  text("Each row represents a day. Position represents time.", 65, 363);

  stroke(gridColour);
  line(65, 380, 895, 380);
}

// TIMELINE: alternating day backgrounds and grid lines.
void drawTimeline() {
  // Alternating background bands.
  noStroke();

  for (int day = 1; day <= totalDays; day++) {
    float y;

    if (totalDays == 1) {
      y = (plotTop + plotBottom) / 2;
    } else {
      y = map(day, 1, totalDays, plotTop, plotBottom);
    }

    float bandHeight;

    if (totalDays == 1) {
      bandHeight = 38;
    } else {
      bandHeight = (plotBottom - plotTop) / (totalDays - 1);
    }

    if (day % 2 == 0) {
      fill(249, 243, 241);
      rect(plotLeft, y - bandHeight / 2,
           plotRight - plotLeft, bandHeight);
    }
  }

  // Horizontal guide lines.
  stroke(gridColour);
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

  // Vertical time guides.
  int[] hours = {7, 12, 17, 23};

  for (int hour : hours) {
    float x = map(hour, 7, 23, plotLeft, plotRight);

    stroke(235, 226, 220);
    line(x, plotTop - 12, x, plotBottom + 12);
  }

  // Time labels.
  fill(mutedText);
  noStroke();
  textFont(smallFont);
  textAlign(CENTER);

  for (int hour : hours) {
    float x = map(hour, 7, 23, plotLeft, plotRight);
    text(nf(hour, 2) + ":00", x, 840);
  }

  fill(burgundy);
  textFont(bodyFont);
  text("TIME OF DAY", (plotLeft + plotRight) / 2, 860);

  // Day labels.
  textAlign(RIGHT);
  textFont(smallFont);
  fill(mutedText);

  for (int day = 1; day <= totalDays; day++) {
    float y;

    if (totalDays == 1) {
      y = (plotTop + plotBottom) / 2;
    } else {
      y = map(day, 1, totalDays, plotTop, plotBottom);
    }

    text("DAY " + day, 90, y + 4);
  }
}

// EMOTION KEY.
void drawLegend() {
  fill(paperColour);
  noStroke();
  rect(955, 300, 290, 280);

  stroke(gridColour);
  noFill();
  rect(955, 300, 290, 280);

  fill(burgundy);
  textFont(titleFont);
  textSize(26);
  textAlign(LEFT);
  text("Emotions", 980, 345);

  fill(mutedText);
  textFont(smallFont);
  textSize(11);
  text("COLOUR KEY", 980, 375);
  textAlign(RIGHT);
  text("COUNT", 1215, 375);

  String[] emotions = {
    "Happy", "Sad", "Stressed", "Calm",
    "Excited", "Tired", "Irritated"
  };

  for (int i = 0; i < emotions.length; i++) {
    float y = 410 + i * 22;

    fill(getEmotionColour(emotions[i]));
    noStroke();
    rect(980, y - 11, 23, 13, 3);

    fill(darkText);
    textFont(bodyFont);
    textSize(13);
    textAlign(LEFT);
    text(emotions[i], 1018, y);

    fill(mutedText);
    textFont(smallFont);
    textAlign(RIGHT);
    text(countEmotion(emotions[i]), 1215, y);
  }
}

// INTENSITY KEY.
void drawIntensityKey() {
  fill(paperColour);
  noStroke();
  rect(955, 605, 290, 235);

  stroke(gridColour);
  noFill();
  rect(955, 605, 290, 235);

  fill(burgundy);
  textFont(titleFont);
  textSize(26);
  textAlign(LEFT);
  text("Intensity", 980, 650);

  fill(mutedText);
  textFont(smallFont);
  textSize(12);
  text("CIRCLE SIZE REPRESENTS STRENGTH", 980, 675);

  for (int i = 1; i <= 5; i++) {
    float circleSize = i * 5 + 5;
    float circleY = 710 + (i - 1) * 28;

    fill(blush);
    noStroke();
    ellipse(990, circleY, circleSize, circleSize);

    fill(darkText);
    textFont(smallFont);
    textAlign(LEFT);
    text("Level " + i, 1020, circleY + 4);
  }
}


// Count observations for each emotion.
int countEmotion(String emotion) {
  int count = 0;

  for (MoodObservation observation : observations) {
    if (observation.emotion.equals(emotion)) {
      count++;
    }
  }

  return count;
}

// COLOUR PALETTE.
color getEmotionColour(String emotion) {
  if (emotion.equals("Happy")) {
    return color(241, 183, 83);
  } else if (emotion.equals("Sad")) {
    return color(112, 151, 207);
  } else if (emotion.equals("Stressed")) {
    return color(190, 82, 101);
  } else if (emotion.equals("Calm")) {
    return color(111, 164, 132);
  } else if (emotion.equals("Excited")) {
    return color(230, 133, 91);
  } else if (emotion.equals("Tired")) {
    return color(151, 119, 184);
  } else {
    return color(199, 111, 151);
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

  // Draw an individual observation.
  void display() {
    // Subtle white outline.
    stroke(255);
    strokeWeight(2);

    fill(moodColour);
    ellipse(x, y, displaySize, displaySize);

    // Small centre highlight.
    noStroke();
    fill(255, 100);
    ellipse(x - 2, y - 2, 3, 3);
  }

  // Check whether the mouse is over the observation.
  boolean isHovered() {
    return dist(mouseX, mouseY, x, y) < displaySize / 2 + 3;
  }

  // Display a burgundy tooltip.
  void displayTooltip() {
    String firstLine = "DAY " + dayNumber + "  |  " + time;
    String secondLine = emotion + "  |  Intensity: " + intensity;

    float boxWidth = 330;
    float boxHeight = 120;

    float boxX = mouseX + 20;
    float boxY = mouseY + 20;

    if (boxX + boxWidth > width - 10) {
      boxX = mouseX - boxWidth - 20;
    }

    if (boxY + boxHeight > height - 10) {
      boxY = mouseY - boxHeight - 20;
    }

    boxX = constrain(boxX, 10, width - boxWidth - 10);
    boxY = constrain(boxY, 10, height - boxHeight - 10);

    // Tooltip background.
    fill(burgundy);
    noStroke();
    rect(boxX, boxY, boxWidth, boxHeight, 9);

    // Decorative accent.
    fill(blush);
    rect(boxX + 15, boxY + 15, 4, 75, 2);

    // Text.
    fill(255, 248, 242);
    textAlign(LEFT);
    textFont(bodyFont);
    textSize(14);

    text(firstLine, boxX + 30, boxY + 30);
    text(secondLine, boxX + 30, boxY + 55);

    fill(241, 211, 211);
    textFont(smallFont);
    textLeading(17);
    text(context, boxX + 30, boxY + 73,
         boxWidth - 45, 38);
  }
}


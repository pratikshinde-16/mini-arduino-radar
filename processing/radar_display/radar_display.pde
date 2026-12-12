import processing.serial.*;
import java.util.ArrayList;

Serial myPort;

int iAngle = 90;
int iDistance = 0;

final int MAX_DISTANCE = 40;
final int CENTER_X = 500;
final int CENTER_Y = 600;
final int RADAR_RADIUS = 450;

ArrayList<RadarEcho> echoes = new ArrayList<RadarEcho>();

int lastPacketTime = 0;

void setup() {
  size(1000, 700);
  smooth(8);
  frameRate(60);

  println(Serial.list());

  // Change COM6 if your Arduino uses another port.
  myPort = new Serial(this, "COM6", 9600);
  myPort.clear();
  myPort.bufferUntil('.');

  background(0);
}

void draw() {
  background(0);

  drawRadarGrid();
  drawEchoes();
  drawSweep();
  drawHUD();
}

void serialEvent(Serial port) {
  String packet = port.readStringUntil('.');

  if (packet == null) return;

  packet = trim(packet);
  packet = packet.substring(0, packet.length() - 1);

  String[] values = split(packet, ',');

  if (values.length != 2) return;

  try {
    int angle = int(trim(values[0]));
    int distance = int(trim(values[1]));

    if (angle >= 0 && angle <= 180 && distance >= 0) {
      iAngle = angle;
      iDistance = distance;
      lastPacketTime = millis();

      // Store each valid target reading as a fading echo.
      if (distance > 0 && distance <= MAX_DISTANCE) {
        echoes.add(new RadarEcho(angle, distance, millis()));
      }
    }
  }
  catch (Exception e) {
    println("Invalid data: " + packet);
  }
}

void drawRadarGrid() {
  pushMatrix();
  translate(CENTER_X, CENTER_Y);

  // Radar grid
  noFill();
  stroke(0, 115, 45);
  strokeWeight(1.5);

  for (int r = 1; r <= 4; r++) {
    float diameter = RADAR_RADIUS * 2 * r / 4.0;
    arc(0, 0, diameter, diameter, PI, TWO_PI);
  }

  // Main axes and angle lines
  stroke(0, 150, 55);
  strokeWeight(1.2);

  line(-RADAR_RADIUS, 0, RADAR_RADIUS, 0);

  for (int a = 30; a <= 150; a += 30) {
    float x = RADAR_RADIUS * cos(radians(a));
    float y = -RADAR_RADIUS * sin(radians(a));
    line(0, 0, x, y);
  }

  // Radar center
  noStroke();
  fill(0, 220, 90);
  ellipse(0, 0, 6, 6);

  popMatrix();

  // Range labels
  fill(0, 200, 80);
  textSize(12);
  textAlign(CENTER);

  text("10 cm", 556, 585);
  text("20 cm", 665, 585);
  text("30 cm", 778, 585);
  text("40 cm", 890, 585);

  text("30°", 885, 375);
  text("60°", 725, 212);
  text("90°", 500, 143);
  text("120°", 275, 212);
  text("150°", 115, 375);
}

void drawSweep() {
  pushMatrix();
  translate(CENTER_X, CENTER_Y);

  float x = RADAR_RADIUS * cos(radians(iAngle));
  float y = -RADAR_RADIUS * sin(radians(iAngle));

  // Soft green glow behind the sweep
  for (int w = 18; w >= 4; w -= 4) {
    stroke(0, 255, 90, 18);
    strokeWeight(w);
    line(0, 0, x, y);
  }

  // Bright sweep line
  stroke(70, 255, 110);
  strokeWeight(2.5);
  line(0, 0, x, y);

  popMatrix();
}

void drawEchoes() {
  pushMatrix();
  translate(CENTER_X, CENTER_Y);

  int now = millis();

  for (int i = echoes.size() - 1; i >= 0; i--) {
    RadarEcho e = echoes.get(i);
    float age = (now - e.created) / 1800.0;

    // Remove old echoes after 1.8 seconds
    if (age >= 1.0) {
      echoes.remove(i);
      continue;
    }

    float radius = map(
      e.distance, 0, MAX_DISTANCE,
      0, RADAR_RADIUS
    );

    float x = radius * cos(radians(e.angle));
    float y = -radius * sin(radians(e.angle));

    float fade = 1.0 - age;

    // Expanding ripple rings around the target
    for (int ring = 0; ring < 3; ring++) {
      float phase = (age * 2.0 + ring / 3.0) % 1.0;
      float rippleSize = 8 + phase * 55;
      float alpha = 190 * fade * (1.0 - phase);

      noFill();
      stroke(255, 25, 25, alpha);
      strokeWeight(2);
      ellipse(x, y, rippleSize, rippleSize);
    }

    // Red target glow
    noStroke();
    fill(255, 0, 0, 25 * fade);
    ellipse(x, y, 42, 42);

    fill(255, 0, 0, 55 * fade);
    ellipse(x, y, 26, 26);

    // Bright echo core
    fill(255, 35, 35, 240 * fade);
    ellipse(x, y, 12, 12);

    fill(255, 180, 180, 255 * fade);
    ellipse(x, y, 4, 4);
  }

  popMatrix();
}

void drawHUD() {
  // Bottom information panel
  noStroke();
  fill(0);
  rect(0, 615, width, 85);

  stroke(0, 120, 45);
  strokeWeight(1);
  line(15, 617, 985, 617);

  fill(0, 255, 100);
  textAlign(LEFT);
  textSize(17);
  text("RADAR SYSTEM", 20, 647);

  textSize(14);
  text("ANGLE: " + iAngle + " deg", 235, 647);

  if (lastPacketTime == 0 || millis() - lastPacketTime > 2000) {
    fill(255, 170, 0);
    text("NO SERIAL DATA", 440, 647);
  } else {
    fill(0, 255, 100);
    text("DISTANCE: " +
      (iDistance > 0 && iDistance <= MAX_DISTANCE
      ? iDistance + " cm" : "OUT OF RANGE"), 440, 647);
  }

  fill(255, 55, 55);
  text("RED = TARGET ECHO", 735, 647);

  fill(0, 170, 65);
  textSize(11);
  text("RANGE: 40 CM", 20, 677);
  text("LIVE ULTRASONIC SCAN", 780, 677);
}

class RadarEcho {
  int angle;
  int distance;
  int created;

  RadarEcho(int a, int d, int t) {
    angle = a;
    distance = d;
    created = t;
  }
}

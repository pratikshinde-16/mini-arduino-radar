/*
  Mini Arduino Radar System
  -------------------------
  An HC-SR04 ultrasonic sensor on an SG90 servo sweeps from 15 to 165 degrees.
  For every degree it measures the distance, sends "angle,distance." over serial
  (read by the Processing display) and switches a buzzer + LED on when an
  object is closer than ALERT_DISTANCE_CM.

  Pins:  HC-SR04 Trig = D10, Echo = D11 | Servo signal = D12
         Buzzer = D8 | LED (with 220 ohm resistor) = D7
*/

#include <Servo.h>

// Ultrasonic sensor pins
const int trigPin = 10;
const int echoPin = 11;

// Alert pins
const int buzzerPin = 8;
const int ledPin = 7;

// Settings
const int MIN_ANGLE = 15;
const int MAX_ANGLE = 165;
const int ALERT_DISTANCE_CM = 20;

long duration;
int distance;

Servo myServo;

void setup() {
  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);
  pinMode(buzzerPin, OUTPUT);
  pinMode(ledPin, OUTPUT);

  digitalWrite(buzzerPin, LOW);
  digitalWrite(ledPin, LOW);

  Serial.begin(9600);
  myServo.attach(12);
}

void loop() {
  // Sweep forward: 15 -> 165 degrees
  for (int i = MIN_ANGLE; i <= MAX_ANGLE; i++) {
    scanAt(i);
  }

  // Sweep back: 165 -> 15 degrees
  for (int i = MAX_ANGLE; i >= MIN_ANGLE; i--) {
    scanAt(i);
  }
}

// Move the servo, measure, update alerts and send the reading to the PC
void scanAt(int angle) {
  myServo.write(angle);
  delay(30);

  distance = calculateDistance();

  // Alert: object detected within ALERT_DISTANCE_CM (0 means no echo)
  if (distance > 0 && distance <= ALERT_DISTANCE_CM) {
    digitalWrite(buzzerPin, HIGH);
    digitalWrite(ledPin, HIGH);
  } else {
    digitalWrite(buzzerPin, LOW);
    digitalWrite(ledPin, LOW);
  }

  // Packet format: angle,distance.   (the '.' ends the packet)
  Serial.print(angle);
  Serial.print(",");
  Serial.print(distance);
  Serial.print(".");
}

// Returns distance in cm, or 0 if no echo was received
int calculateDistance() {
  digitalWrite(trigPin, LOW);
  delayMicroseconds(5);

  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);

  duration = pulseIn(echoPin, HIGH, 30000);  // 30 ms timeout

  if (duration == 0) {
    return 0;
  }

  return duration * 0.034 / 2;  // speed of sound 0.034 cm/us, halved for round trip
}

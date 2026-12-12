# Mini Arduino Radar System

An ultrasonic radar built with an Arduino UNO. An **HC-SR04** distance sensor mounted on an **SG90 servo** sweeps from 15° to 165°, measures the distance at every degree, and shows the result as a live radar screen on a PC (made with Processing). A **buzzer and LED** switch on automatically when an object is closer than 20 cm.

Built as a first-year Computer Engineering mini project at Nutan Maharashtra Institute of Engineering & Technology (NMIET).

![Language: C++ (Arduino)](https://img.shields.io/badge/Arduino-C%2B%2B-00979D) ![Display: Processing](https://img.shields.io/badge/Display-Processing-1e90ff) ![License: MIT](https://img.shields.io/badge/License-MIT-green)

## How it works

1. The Arduino sends a 10 µs pulse to the sensor's **Trig** pin; the sensor emits 40 kHz sound.
2. The sound reflects off an object and the **Echo** pin stays HIGH for the round-trip time.
3. Distance = `time × 0.034 / 2` cm.
4. The servo steps one degree at a time (15° → 165° and back), one reading per angle.
5. Each reading is sent over serial (9600 baud) as `angle,distance.` for example `45,15.`
6. If the distance is between 1 and 20 cm, the buzzer and LED turn ON, otherwise OFF.
7. The Processing sketch reads the packets and draws the sweep line and red echo ripples.

## Components

| Component | Purpose |
|---|---|
| Arduino UNO | Main controller |
| HC-SR04 ultrasonic sensor | Distance measurement |
| SG90 servo motor | Rotates the sensor |
| Buzzer (active) | Audio warning |
| LED + 220 Ω resistor | Visual warning |
| Breadboard, jumper wires, USB cable | Connections and power |

## Wiring

| Part | Pin | Arduino |
|---|---|---|
| HC-SR04 | VCC / GND | 5V / GND |
| HC-SR04 | Trig | D10 |
| HC-SR04 | Echo | D11 |
| SG90 servo | Signal | D12 |
| SG90 servo | VCC / GND | 5V / GND |
| Buzzer | + / − | D8 / GND |
| LED | Anode (through 220 Ω) | D7 |
| LED | Cathode | GND |

## Repository structure

```
mini-arduino-radar/
├── arduino/mini_radar/mini_radar.ino        # Arduino sketch (sensor, servo, alerts, serial)
├── processing/radar_display/radar_display.pde  # Radar screen on the PC
├── docs/index.html                          # Interactive 3D project presentation
├── LICENSE
└── README.md
```

## Getting started

### 1. Upload the Arduino sketch
1. Install the [Arduino IDE](https://www.arduino.cc/en/software).
2. Open `arduino/mini_radar/mini_radar.ino`.
3. Select **Tools → Board → Arduino UNO** and the correct **Port**.
4. Click **Upload**. The servo should start sweeping.

### 2. Run the radar display
1. Install [Processing](https://processing.org/download).
2. Open `processing/radar_display/radar_display.pde`.
3. Find the line `myPort = new Serial(this, "COM6", 9600);` and change `COM6` to your Arduino's port (the Arduino IDE shows it under **Tools → Port**; the console of Processing also prints the list of ports).
4. **Close the Arduino Serial Monitor** (only one program can use the port), then press **Run**.

The display shows a 40 cm range. Objects appear as fading red echoes.

## Presentation

`docs/index.html` is the 3D interactive project presentation. Open it in a browser (use the arrow keys to move between slides). If GitHub Pages is enabled for this repository, it is also available online.

## Troubleshooting

| Problem | Fix |
|---|---|
| Processing shows "NO SERIAL DATA" | Wrong COM port, or the Serial Monitor is open |
| Servo jitters or Arduino resets | Servo draws too much current from USB; power it from an external 5 V supply (share GND) |
| Buzzer stays ON constantly | Check it is an active buzzer; passive buzzers need `tone()` |
| Distance always 0 | Check Trig/Echo wiring; nothing within sensor range |

## Limitations and future scope

- Short range (about 2 cm to 4 m), and the display is scaled to 40 cm.
- Soft or angled surfaces reflect sound poorly; temperature and noise affect accuracy.
- Narrow beam and a slow scan.
- Future: wireless monitoring (Bluetooth / Wi-Fi), smarter detection and alerts.

## Team

Pratik, Parth, Pratik, Piyush, Pranav and Pranav, CE / B, NMIET.

## Acknowledgements

The base radar idea and the Arduino-to-Processing serial format are adapted from the "Arduino Radar Project" tutorial by Superb Tech (YouTube). The buzzer/LED alert system, the redesigned Processing display, and the presentation were added by our team.

## License

Released under the [MIT License](LICENSE).

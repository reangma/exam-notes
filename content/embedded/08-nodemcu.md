# 8. NodeMCU 활용

WiFi 내장 보드 NodeMCU(ESP8266)를 아두이노 IDE로 프로그래밍하고, 라즈베리파이를 MQTT broker 로 삼아 NodeMCU · RPi · 스마트폰 · Flask 가 메시지를 주고받는다.

## NodeMCU

**NodeMCU**: 라즈베리파이나 아두이노 같은 **오픈소스 개발 보드**. **WiFi 기능이 구현**되어 있어 사물인터넷(IoT)용으로 사용하기 좋은 **MCU**.

MCU (micro controller unit)
: 임베디드 시스템을 위해 고안됨. **CPU, RAM, 입출력 모듈을 하나의 칩에 구현**한 것(**SoC**, System on Chip)으로 정해진 기능을 수행. PC보다 낮은 성능, **프로그래밍된 기능만 수행** (코드를 갱신할 필요가 거의 없는 장치에 사용)

- NodeMCU 의 **ESP-12E 모듈**은 **ESP8266** 을 내장
- SoC 칩 ESP8266 = **CPU + RAM + WiFi (2.4GHz)** 가 하나의 칩에

### NodeMCU 핀맵

| 핀 | 용도 |
|---|---|
| **D0 ~ D8** | GPIO 용 **디지털 핀 9개** |
| **A0** | **아날로그 입력** 핀 |

{: .중요 }
> 실제 내부 ESP8266 의 핀 번호와 보드에 적힌 핀 번호가 **다르다**. 아두이노 IDE로 프로그래밍할 때는 **보드에 적힌 번호(A0, D0~D8)** 를 사용한다.

{: .시험 }
> 라즈베리파이는 ADC가 없어 MCP3008 이 필요했지만, **NodeMCU 는 A0 아날로그 입력 핀**이 있다. (`analogRead(A0)` → 0 ~ 1023)

---

## NodeMCU 개발환경 설정

### 1. PC 와 연결

- **데이터 전송이 가능한 Micro USB B(5핀) 케이블** → NodeMCU 전원 공급 + PC에서 빌드한 프로그램 업로드
- Windows: 장치 관리자 > 포트 에서 **"USB-SERIAL CH340 (COM#)"** 확인 (COM 번호는 PC마다 다름)
- 안 보이면 **CH340 드라이버** 설치 (`https://sparks.gogo.co.nz/ch340.html`), MacOS 도 동일 사이트에서 설치

### 2. 아두이노 IDE 설치 및 ESP8266 보드 추가

아두이노 IDE는 원래 아두이노 보드용이므로 **ESP8266 보드는 수동으로 추가**해야 함.

1. `https://www.arduino.cc/en/software` 에서 아두이노 IDE 설치
2. **File > Preferences** (Mac: Arduino IDE > Preferences) → **"Additional boards manager URLs"** 에 **ESP8266 Community 의 URL** 붙여넣기
   ("Click for a list of unofficial board support URLs" 에서 찾아서 복사)
3. **Tools > Board > Boards manager** → `esp8266` 검색 → **esp8266 by ESP8266 Community** 설치
4. **Tools > Board > esp8266 > NodeMCU 1.0 (ESP-12E Module)** 선택
5. **Tools > Port** 에서 NodeMCU 의 COM 포트 설정 (Mac: 터미널에서 `ls -al /dev/cu*` 로 확인)

{: .주의 }
> 아두이노 IDE를 **재시작하면** 4번(보드 선택)과 5번(포트 설정)을 **다시** 해야 한다.

---

## 아두이노 프로그래밍

### 아두이노 IDE 기능

| 기능 | 설명 |
|---|---|
| **확인** (✓) | NodeMCU에서 실행될 프로그램의 소스코드 **컴파일** |
| **업로드** (→) | 컴파일된 실행 파일을 NodeMCU에 **업로드**. 완료되면 NodeMCU가 **리셋**되고 프로그램 실행 |
| **시리얼 모니터** | 시리얼 통신으로 NodeMCU 의 상태를 터미널로 확인 |
| 코딩창 / 컴파일창 | 소스코드 작성 / 컴파일 메시지 출력 |

### 코드 구조

| 부분 | 설명 |
|---|---|
| 변수 선언 | 사용할 변수 선언 |
| **`void setup()`** | 프로그램 실행 시 **한 번만** 실행. 보통 **초기 설정** |
| **`void loop()`** | 실제로 실행되어야 할 내용. **계속 반복** |

- 예제: **File > Examples > 01.Basics > Blink**

{: .시험 }
> 파이썬과 비교: `setup()` = 파일 위쪽의 `GPIO.setup(...)` 부분, `loop()` = `while True:` 안쪽

## [실습 1] NodeMCU LED 깜빡이기

### 배선

준비물: **220Ω 저항, LED**

| NodeMCU | LED |
|---|---|
| **D0** | **+ 극** |
| **GND** | **− 극** |

### 코드 (Blink 수정)

```cpp
int led_pin = D0;                 // NodeMCU 의 디지털 입출력 핀 D0 에 LED 연결

void setup() {
  pinMode(led_pin, OUTPUT);       // led_pin(D0)을 출력으로 설정
}

void loop() {
  digitalWrite(led_pin, HIGH);    // led_pin(D0)을 HIGH 로 출력
  delay(2000);                    // 2000ms(2초)간 대기
  digitalWrite(led_pin, LOW);     // led_pin(D0)을 LOW 로 출력
  delay(1000);                    // 1000ms(1초)간 대기
}
```

**확인(컴파일) → 업로드** → NodeMCU 가 리셋되고 LED가 깜빡임

{: .주의 }
> `delay()` 는 **ms 단위** (파이썬 `time.sleep()` 은 초 단위). `delay(2000)` = 2초.

| 파이썬 (RPi) | 아두이노 (NodeMCU) |
|---|---|
| `GPIO.setup(pin, GPIO.OUT)` | `pinMode(pin, OUTPUT)` |
| `GPIO.output(pin, GPIO.HIGH)` | `digitalWrite(pin, HIGH)` |
| `GPIO.input(pin)` | `digitalRead(pin)` |
| `readadc(0)` (MCP3008) | `analogRead(A0)` |
| `time.sleep(1)` | `delay(1000)` |
| `print(x)` | `Serial.println(x)` (`setup` 에 `Serial.begin(115200)`) |

{: .참고 }
> Pi 에서: `~/final/07_arduino/01_blink/01_blink.ino`. 버튼(`03_button_led`), A0 아날로그(`04_analog_a0`) 변형도 같은 폴더에 있다.

---

## MQTT

**MQTT** (Message Queuing Telemetry Transport)
: **IoT를 위한 저전력의 경량 메시징 프로토콜**. 무선으로 인터넷에 연결된 임베디드 기기들의 통신을 목적으로 만들어짐. 리소스를 매우 적게 요구해 **사물인터넷에 최적화**.

### MQTT 통신 방법

- **broker** 라고 불리는 **server** 가 중계
- **client** 들은 임의의 **topic** 을 **subscribe(구독)** 하거나, topic 에 메시지를 **publish(게시)**
- 한 client 가 topic 에 publish 하면 → broker 는 그 topic 을 **구독 중인 client 들에게** 메시지를 보냄 (**RSS 피드, 트위터**와 비슷)

RSS (rich site summary)
: 여러 사이트를 방문할 필요 없이 각 사이트의 최신 정보만 골라 한자리에서 보게 하는 콘텐츠 표현 방식

- 예) 온도 센서가 topic **"temperature"** 에 28도를 publish → 이 topic 을 subscribe 하는 client 들이 온도 데이터를 얻음

{: .시험 }
> **broker(server)** = 중계자 (실습에서는 **라즈베리파이의 Mosquitto**), **publish** = 게시(보내기), **subscribe** = 구독(받기), **topic** = 메시지 주제(채널). MQTT 기본 포트 = **1883**.

### 실습 환경

```
            ┌────────── IP 공유기 / 핫스팟 (WiFi) ──────────┐
 NodeMCU (client) ── publish/subscribe ── 라즈베리파이 (MQTT server + client)
 스마트폰 (client) ─────────────────────────┘
```

### PC/노트북 핫스팟 설정

- NodeMCU(ESP8266)의 WiFi 는 **2.4GHz** → 핫스팟 네트워크 속성에서 "편집" → 네트워크 대역을 **"2.4GHz"** 로 설정 → 저장

{: .주의 }
> 핫스팟이 5GHz 면 NodeMCU 가 **WiFi 에 연결되지 않는다**.

---

## 라즈베리파이를 MQTT server/client 로 사용

**Mosquitto**: MQTT 프로토콜 버전 3.1을 구현하는 **오픈소스 메시지 브로커(MQTT server)**. 가볍고 저전력이라 IoT 기기에 적합.

### Mosquitto (MQTT server) 설치

```bash
$ sudo apt-get update
$ sudo apt-get install mosquitto
$ sudo service mosquitto status           # active (running) 확인
$ sudo service mosquitto restart          # daemon(background)으로 재시작
```

- 정상 설치되면 Mosquitto 는 이미 **daemon 으로 background 실행 중**

### 외부 기기 접속 허용 설정

```bash
$ sudo vi /etc/mosquitto/mosquitto.conf
```

```
pid_file /run/mosquitto/mosquitto.pid
persistence true
persistence_location /var/lib/mosquitto/
log_dest file /var/log/mosquitto/mosquitto.log
include_dir /etc/mosquitto/conf.d
bind_address 0.0.0.0          # 추가: 모든 IP 주소 허용
allow_anonymous true          # 추가: 인터넷을 통한 외부 기기의 Mosquitto 접속 허용
```

```bash
$ sudo apt-get install ufw
$ sudo ufw allow 1883                     # Mosquitto 포트(1883) 열기
$ sudo service mosquitto restart          # 설정 적용
```

{: .시험 }
> 외부 접속 허용 2줄: **`bind_address 0.0.0.0`**, **`allow_anonymous true`** + 포트 열기 **`sudo ufw allow 1883`**

### Mosquitto client (MQTT client) 테스트

```bash
$ sudo apt-get install mosquitto-clients

# 터미널 1: testTopic 구독 (-d = debug message 출력)
$ mosquitto_sub -d -t testTopic

# 터미널 2: testTopic 에 게시
$ mosquitto_pub -d -t testTopic -m "Hello world!"
```

→ 터미널 1 에 `Hello world!` 출력

| 옵션 | 의미 |
|---|---|
| `-t` | **topic** |
| `-m` | **message** |
| `-d` | debug message 출력 |
| `-h` | broker 주소 (생략하면 localhost) |

---

## [실습 2] NodeMCU 를 MQTT client 로 사용

### 준비

1. **Sketch > Include Library > Manage Libraries** → `pubsubclient` 검색 → **PubSubClient** 설치
2. **File > Examples > PubSubClient > mqtt_esp8266** 예제 열기
3. ssid / password / mqtt_server 수정

```cpp
const char* ssid = "100685_HOTSPOT";         // WiFi 이름
const char* password = "ad123456789!";       // WiFi 암호
const char* mqtt_server = "192.168.137.76";  // MQTT server(broker)의 IP 주소 또는 도메인명 (= 라즈베리파이)
```

### 코드 (mqtt_esp8266)

```cpp
#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";
const char* password = "ad123456789!";
const char* mqtt_server = "192.168.137.76";

WiFiClient espClient;
PubSubClient client(espClient);
unsigned long lastMsg = 0;
#define MSG_BUFFER_SIZE (50)
char msg[MSG_BUFFER_SIZE];
int value = 0;

void setup_wifi() {
  delay(10);
  Serial.println();
  Serial.print("Connecting to ");
  Serial.println(ssid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  randomSeed(micros());
  Serial.println("");
  Serial.println("WiFi connected");
  Serial.println("IP address: ");
  Serial.println(WiFi.localIP());
}

void callback(char* topic, byte* payload, unsigned int length) {
  Serial.print("Message arrived [");
  Serial.print(topic);
  Serial.print("] ");
  for (int i = 0; i < length; i++) {
    Serial.print((char)payload[i]);
  }
  Serial.println();
  // 구독 중인 토픽에서 메시지로 온 문자가 '1' 이면 LED ON
  if ((char)payload[0] == '1') {
    digitalWrite(BUILTIN_LED, LOW);
  }
  // 구독 중인 토픽에서 메시지로 온 문자가 '0' 이면 LED OFF
  else {
    digitalWrite(BUILTIN_LED, HIGH);
  }
}

void reconnect() {
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
      client.publish("outTopic", "hello world");
      client.subscribe("inTopic");
    } else {
      Serial.print("failed, rc=");
      Serial.print(client.state());
      Serial.println(" try again in 5 seconds");
      delay(5000);
    }
  }
}

void setup() {
  pinMode(BUILTIN_LED, OUTPUT);
  Serial.begin(115200);
  setup_wifi();
  client.setServer(mqtt_server, 1883);
  client.setCallback(callback);
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();

  unsigned long now = millis();
  if (now - lastMsg > 2000) {
    lastMsg = now;
    ++value;
    snprintf (msg, MSG_BUFFER_SIZE, "hello world #%ld", value);
    Serial.print("Publish message: ");
    Serial.println(msg);
    client.publish("outTopic", msg);
  }
}
```

### 동작

| 방향 | 토픽 | 내용 |
|---|---|---|
| NodeMCU **구독** | **inTopic** | 메시지 첫 글자가 **'1' → 파란색 LED ON**, **'0' → OFF** |
| NodeMCU **게시** | **outTopic** | **2초마다** `hello world #value` (value 는 1씩 증가) |

{: .중요 }
> - NodeMCU 내장 LED(**BUILTIN_LED**)는 **active LOW** → **`LOW` 가 켜짐**, `HIGH` 가 꺼짐. (외부 LED 를 D0 에 달면 반대로 HIGH 가 켜짐)
> - `callback` = 구독한 토픽에 메시지가 오면 **자동 호출** (파이썬 GPIO 이벤트 callback 과 같은 개념)
> - `client.loop()` 를 **loop() 에서 계속 호출**해야 수신 메시지가 처리됨
> - `millis()` = 부팅 후 경과 ms. `now - lastMsg > 2000` 으로 **delay 없이 2초 주기**

### 확인 (라즈베리파이에서)

```bash
$ sudo service mosquitto restart

# NodeMCU 가 게시하는 메시지 받기
$ mosquitto_sub -d -t outTopic
hello world #172
hello world #173
hello world #174

# 새 터미널: NodeMCU LED 제어
$ mosquitto_pub -d -t inTopic -m "0"      # LED OFF
$ mosquitto_pub -d -t inTopic -m "1"      # LED ON
```

{: .참고 }
> Pi 에서: `~/final/07_arduino/02_mqtt_esp8266/02_mqtt_esp8266.ino`.
> 변형: A0 값 게시(`05_mqtt_a0_publish`), 버튼 누르면 게시(`06_mqtt_button_publish`), "on"/"off" 문자열로 외부 LED 제어(`07_mqtt_led_onoff`)

---

## 스마트폰을 MQTT client 로 사용

- 아이폰: App Store 에서 **MQTTool** 다운로드 (안드로이드: MQTT client 앱)
- **Host** = MQTT server 의 IP 주소 또는 도메인명, **Port** = **1883** → Connect

| 스마트폰 동작 | 결과 |
|---|---|
| **outTopic** subscribe | NodeMCU 가 2초마다 게시하는 `hello world #value` 확인 |
| **inTopic** 에 "0" publish | NodeMCU 파란색 LED **OFF** |
| **inTopic** 에 "1" publish | NodeMCU 파란색 LED **ON** |

---

## 파이썬에서 MQTT client 구현

**실습 내용**: 라즈베리파이의 **Flask 웹서버**를 통해 NodeMCU 에 MQTT 메시지를 게시하여 NodeMCU 의 LED 를 켬

```
웹브라우저 ─Request→ Flask 웹서버 + MQTT client (RPi) ─publish→ MQTT server (RPi) ─→ NodeMCU (subscribe)
```

### Paho-MQTT 설치 (가상환경)

```bash
$ mkdir py_mqtt_client
$ cd py_mqtt_client
$ python -m venv .venv
$ source .venv/bin/activate
$ pip install paho-mqtt
$ pip install flask
$ deactivate

$ cd py_mqtt_client
$ source .venv/bin/activate
$ python py_mqtt_client.py
$ deactivate
```

## [실습 3] Flask 웹페이지로 NodeMCU LED 제어

### 디렉토리 구성

```
py_mqtt_client/
├── py_mqtt_client.py
└── templates/
    └── main.html
```

### 코드 (py_mqtt_client.py)

```python
#-*-coding:utf-8-*-
import paho.mqtt.client as mqtt                       # Paho-MQTT 패키지 불러오기
from flask import Flask, render_template, request    # Flask 패키지 불러오기

mqttc = mqtt.Client()                                 # MQTT client 객체 생성
app = Flask(__name__)                                 # Flask 웹서버 객체 생성

message = 'NodeMCU LED on'
led = {'name': 'NodeMCU LED pin', 'state': 'ON'}

# Flask 웹서버의 URL 주소로 접근하면 main() 함수 실행
@app.route('/')
def main():
    mqttc.publish('inTopic', '1')    # 토픽 "inTopic" 에 "1" 게시 → NodeMCU LED ON
    templateData = {'message': message, 'led': led}
    return render_template('main.html', **templateData)

# URL 끝에 '/LED/<action>' 을 붙여서 접근하면 action 값에 따라 동작
@app.route('/LED/<action>')
def action(action):
    if action == 'on':
        mqttc.publish('inTopic', '1')
        led['state'] = 'ON'
        message = 'NodeMCU LED on'
    if action == 'off':
        mqttc.publish('inTopic', '0')  # 토픽 "inTopic" 에 "0" 게시 → NodeMCU LED OFF
        led['state'] = 'OFF'
        message = 'NodeMCU LED off'
    templateData = {'message': message, 'led': led}
    return render_template('main.html', **templateData)

if __name__ == "__main__":
    mqttc.connect('localhost', 1883, 60)   # MQTT client 를 MQTT server 에 연결
    mqttc.loop_start()                     # MQTT client 실행
    app.run(host='0.0.0.0', debug=False)   # Flask 웹서버 실행
```

### `mqttc.connect('localhost', 1883, 60)` 인자

| 인자 | 의미 |
|---|---|
| 첫 번째 | MQTT server 의 **IP 주소 또는 도메인명** |
| 두 번째 | MQTT server 의 **포트 번호** (1883) |
| 세 번째 | **keepalive**: 허용된 최대 통신 시간(초). 이 시간 동안 메시지를 보내지 않으면 ping 메시지 송신률이 조정됨 |

{: .시험 }
> 순서: **`connect` → `loop_start` → `app.run`**. `app.run` 은 그 자리에서 멈춰 있으므로 **맨 마지막**에 둔다.
> `loop_start()` = MQTT 처리를 **백그라운드 스레드**로 실행 (Flask 와 같이 쓸 때), `loop_forever()` = 그 자리에서 **계속 대기** (MQTT 만 쓸 때)

### 코드 (templates/main.html)

```html
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>MQTT TEST</title>
</head>
<body>
    <h1>MQTT 메세지로 NodeMCU LED 제어</h1>
    {% if led.state == "ON" %}
    {{led.name}} is currently on (<a href="/LED/off">LED 끄기</a>)
    {% else %}
    {{led.name}} is currently off (<a href="/LED/on">LED 켜기</a>)
    {% endif %}
    <br>
    {% if message %}
    <h2>{{ message }}</h2>
    {% endif %}
</body>
</html>
```

### 실행

```bash
$ sudo service mosquitto restart
$ python py_mqtt_client.py
```

- 스마트폰 웹브라우저에서 접속 → **"LED 끄기"** → inTopic 에 "0" → NodeMCU LED OFF / **"LED 켜기"** → "1" → LED ON

{: .주의 }
> - paho-mqtt **2.x** 에서 `mqtt.Client()` 가 에러/경고를 내면 → **`mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)`**
> - `/LED/abc` 처럼 on/off 외의 값이 오면 지역 변수 `message` 가 정의되지 않아 에러 (강의 코드 그대로의 한계)

{: .참고 }
> Pi 에서: `~/final/04_mqtt/01_flask_mqtt.py` (+ `templates/main.html`)

---

## [응용] 파이썬으로 구독(subscribe) 하기

강의에서는 `mosquitto_sub` 로 받았지만, 파이썬으로 받아서 **LED 를 켜거나 값을 저장**하려면 `on_message` 콜백을 쓴다.

```python
import paho.mqtt.client as mqtt

def on_connect(client, userdata, flags, rc):      # broker 에 연결되면 호출
    print("connected, rc =", rc)
    client.subscribe("outTopic")                  # 구독은 여기서

def on_message(client, userdata, msg):            # 구독한 토픽에 메시지가 오면 호출
    print(msg.topic, msg.payload.decode())        # payload 는 bytes → decode() 로 문자열

mqttc = mqtt.Client()
mqttc.on_connect = on_connect
mqttc.on_message = on_message
mqttc.connect('localhost', 1883, 60)
mqttc.loop_forever()                              # 계속 대기하며 메시지 처리
```

{: .중요 }
> - `msg.payload` 는 **bytes** → 문자열 비교 전에 **`.decode()`**
> - 콜백 안에서 바깥 변수를 바꾸려면 **`global`** (GPIO callback 과 동일)

{: .참고 }
> Pi 에서: 구독 출력 `~/final/04_mqtt/02_mqtt_sub.py`, 게시 한 번 `03_mqtt_pub.py`, RPi 버튼 → NodeMCU `04_button_to_nodemcu.py`,
> 받은 값을 웹에 표시 `05_mqtt_sub_web.py`, NodeMCU 버튼 → RPi LED `06_mqtt_sub_led.py`

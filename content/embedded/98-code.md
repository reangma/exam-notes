# 코드 모음

실습에 나온 **함수 레퍼런스와 전체 소스코드**만 모은 페이지입니다. 설명은 각 강의 페이지에, 여기는 **칠 것**만 있습니다.

## 함수 레퍼런스

### RPi.GPIO

```python
import RPi.GPIO as GPIO
```

| 함수 | 설명 |
|---|---|
| `GPIO.setwarnings(False)` | 불필요한 warning 제거 |
| `GPIO.setmode(GPIO.BCM)` | 핀 번호 모드 설정 (`GPIO.BOARD` / `GPIO.BCM`) |
| `GPIO.setup(channel, GPIO.OUT)` | 핀을 출력으로 설정 |
| `GPIO.setup(channel, GPIO.OUT, initial=GPIO.LOW)` | 초기값과 함께 출력 설정 |
| `GPIO.setup(channel, GPIO.IN, pull_up_down=GPIO.PUD_UP)` | 입력 + pull-up |
| `GPIO.setup(channel, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)` | 입력 + pull-down |
| `GPIO.output(channel, 1)` | 3.3V 출력 (High) |
| `GPIO.output(channel, 0)` | 0V 출력 (Low) |
| `GPIO.input(channel)` | 입력 읽기 |
| `GPIO.add_event_detect(pin, GPIO.RISING, callback=f, bouncetime=300)` | 이벤트 감지 등록 |
| `GPIO.cleanup()` | GPIO 설정 초기화 |

**상수**

| 상수 | 값 |
|---|---|
| `GPIO.HIGH` | 3.3V, `True`, `1` |
| `GPIO.LOW` | 0V, `False`, `0` |
| `GPIO.RISING` | 0 → 1 변화 |

### PWM

```python
p = GPIO.PWM(channel, frequency)   # PWM 인스턴스 생성 (핀번호, 주파수 Hz)
p.start(dc)                        # 초기 duty cycle로 PWM 시작
p.ChangeDutyCycle(dc)              # duty cycle 변경 (0 ~ 100.0)
p.ChangeFrequency(freq)            # 주파수 변경
p.stop()                           # PWM 종료
```

### time

```python
import time

time.sleep(delay)                  # delay 초 대기
time.time()                        # 1970-01-01 00:00:00 이후 경과 시간(초)
```

### spidev (SPI / MCP3008)

```python
import spidev

spi = spidev.SpiDev()              # SPI 인스턴스 생성
spi.open(0, 0)                     # SPI 통신 시작
spi.max_speed_hz = 100000          # 통신 속도 설정
spi.xfer2([1, (8 + adcnum) << 4, 0])   # 데이터 송수신
```

### OLED (I2C)

```python
import adafruit_ssd1306
import busio
from board import SCL, SDA
from PIL import Image, ImageDraw, ImageFont

i2c = busio.I2C(SCL, SDA)                          # I2C 인터페이스 생성
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)

display.fill(0)                                    # 화면 초기화
display.image(image)                               # 이미지 전달
display.show()                                     # 화면에 표시
display.width / display.height                     # 해상도

image = Image.new('1', (width, height))            # '1' = 흑백
draw = ImageDraw.Draw(image)                       # 그리기 객체
draw.rectangle((0, 0, w, h), outline=0, fill=0)    # 0=검정, 255=흰색
draw.text((x, y), "text", font=font, fill=255)
font = ImageFont.load_default()
```

### Flask

```python
from flask import Flask, request, render_template

app = Flask(__name__)                          # 웹서버 객체 (__name__ = 현재 모듈 이름)

@app.route("/")                                # URL "/" 로 접근하면 아래 함수 실행
def hello():
    return "Hello World!"                      # 반환값 = 웹브라우저에 보이는 내용

@app.route("/led/<state>")                     # <state> = URL 의 그 자리 값이 인자로 들어옴
def led(state):
    return "LED " + state

app.run(host="0.0.0.0")                        # 모든 IP에서 접속 허용, 기본 포트 5000
app.run(host="0.0.0.0", port=80, debug=True)   # 포트 / 디버그 모드 지정
```

| 함수 | 설명 |
|---|---|
| `Flask(__name__)` | Flask 웹서버 객체 생성 |
| `@app.route("/path")` | URL 과 함수 연결 (데코레이터) |
| `@app.route("/led/<state>")` | 동적 라우팅: `<state>` 값이 함수 인자로 |
| `app.run(host="0.0.0.0")` | 웹서버 실행 (외부 접속 허용, 포트 5000) |
| `request.args.get("state")` | 쿼리스트링 `?state=on` 값 (없으면 `None`) |
| `request.args.get("state", "error")` | 없으면 기본값 `"error"` |
| `render_template("index.html")` | `templates/` 폴더의 HTML 반환 |
| `render_template("a.html", **templateData)` | 딕셔너리를 템플릿 변수로 전달 |
| `url_for('static', filename='style.css')` | `static/` 폴더 파일 경로 (HTML 안에서 `{{ }}` 로) |

### Jinja2 (templates/*.html)

```html
{{ 변수 }}                                     <!-- 값 출력 -->
{{ pins[pin].name }}                            <!-- 딕셔너리 접근 -->
{% for pin in pins %} ... {% endfor %}          <!-- 반복 -->
{% if led.state == "ON" %} ... {% else %} ... {% endif %}   <!-- 조건 -->
<link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
```

### JavaScript fetch

```javascript
function led_on() {
    fetch("/led/on")                              // Flask 에 요청 (페이지 이동 없음)
        .then(response => response.text())        // 응답을 문자열로 (JSON 이면 .json())
        .then(data => {
            console.log(data);
            let result = document.querySelector("#result");   // id="result" 요소
            result.innerHTML = "<h1>" + data + "</h1>";
        });
}
```

```html
<button onclick="led_on()">LED ON</button>
<div id="result"></div>
```

### requests / json (공공데이터 API)

```python
import requests
from urllib.parse import unquote
import json
from pprint import pprint

decoded_key = unquote(encoded_key)               # Encoding 키 → Decoding 키
response = requests.get(url, params=params)      # GET 요청 (params 딕셔너리 → 쿼리스트링)
response.status_code                             # 200 ~ 299 = 성공
r_dict = json.loads(response.text)               # JSON 문자열 → 딕셔너리
r_dict['response']['header']['resultCode']       # '00' = 정상
r_dict["response"]["body"]["items"]["item"]      # 항목 리스트
item.get("category"), item['obsrValue']          # 'T1H' 기온 / 'WSD' 풍속 ...
json.dumps(d, indent=2, ensure_ascii=False)      # 딕셔너리 → 보기 좋은 문자열
pprint(d)                                        # 딕셔너리 예쁘게 출력
```

### datetime (base_date / base_time)

```python
from datetime import datetime, timedelta

now = datetime.now()
now - timedelta(hours=1)                         # 1시간 전 (minutes=10 → 10분 전)
now.strftime("%Y%m%d")                           # '20261206'
now.strftime("%H00")                             # '1400'  (%H%M → '1432')
now.minute                                       # 분
```

### paho-mqtt

```python
import paho.mqtt.client as mqtt

mqttc = mqtt.Client()                            # paho 2.x 경고 시 mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)
mqttc.connect('localhost', 1883, 60)             # broker 주소, 포트, keepalive(초)
mqttc.publish('inTopic', '1')                    # 토픽에 메시지 게시
mqttc.subscribe('outTopic')                      # 토픽 구독
mqttc.on_connect = on_connect                    # 연결되면 호출할 함수
mqttc.on_message = on_message                    # 메시지 오면 호출할 함수
mqttc.loop_start()                               # 백그라운드 스레드로 실행 (Flask 와 함께)
mqttc.loop_forever()                             # 그 자리에서 계속 대기 (MQTT 만)
mqttc.loop_stop(); mqttc.disconnect()

def on_connect(client, userdata, flags, rc): ...
def on_message(client, userdata, msg):
    msg.topic, msg.payload.decode()              # payload 는 bytes → decode()
```

### 아두이노 (NodeMCU)

| 함수 | 설명 |
|---|---|
| `void setup()` | 시작 시 한 번 실행 (초기 설정) |
| `void loop()` | 계속 반복 실행 |
| `pinMode(D0, OUTPUT)` | 출력 설정 (`INPUT`, `INPUT_PULLUP`) |
| `digitalWrite(D0, HIGH)` | 디지털 출력 (`HIGH` / `LOW`) |
| `digitalRead(D1)` | 디지털 입력 읽기 |
| `analogRead(A0)` | 아날로그 입력 (0 ~ 1023) |
| `delay(1000)` | **ms** 단위 대기 (1000 = 1초) |
| `millis()` | 부팅 후 경과 ms |
| `Serial.begin(115200)` | 시리얼 통신 시작 (모니터 속도도 115200) |
| `Serial.print(x)` / `Serial.println(x)` | 시리얼 출력 (줄바꿈 없음 / 있음) |
| `BUILTIN_LED` | 내장 LED (**active LOW**: `LOW` = 켜짐) |

### ESP8266WiFi / PubSubClient

```cpp
#include <ESP8266WiFi.h>
#include <PubSubClient.h>

WiFiClient espClient;
PubSubClient client(espClient);

WiFi.mode(WIFI_STA);                             // station(클라이언트) 모드
WiFi.begin(ssid, password);                      // WiFi 연결 시작
WiFi.status() != WL_CONNECTED                    // 연결될 때까지 대기 조건
WiFi.localIP()                                   // 받은 IP

client.setServer(mqtt_server, 1883);             // broker 주소, 포트
client.setCallback(callback);                    // 메시지 오면 호출할 함수
client.connect(clientId.c_str());                // broker 연결 (성공하면 true)
client.connected();                              // 연결 상태
client.subscribe("inTopic");                     // 구독
client.publish("outTopic", msg);                 // 게시
client.loop();                                   // loop() 에서 계속 호출 (수신 처리)

void callback(char* topic, byte* payload, unsigned int length) {
    (char)payload[0] == '1'                      // 첫 글자 비교
}
```

---

## 전체 소스코드 — 중간 (1~5강)

### led_ex01.py — 첫 LED (BOARD 모드)

```python
import RPi.GPIO as GPIO
import time

GPIO.setmode(GPIO.BOARD)

LED = 8

GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

try:
    while 1:
        GPIO.output(LED, GPIO.HIGH)
        time.sleep(0.5)

        GPIO.output(LED, GPIO.LOW)
        time.sleep(0.5)
except KeyboardInterrupt:
    pass

GPIO.cleanup()
```

### LED_Blink.py — LED 깜빡이기 (BCM 모드)

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

led_pin = 4                      # GPIO 4

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(led_pin, GPIO.OUT)

for i in range(10):
    GPIO.output(led_pin, 1)      # LED 켜짐
    time.sleep(1)
    GPIO.output(led_pin, 0)      # LED 꺼짐
    time.sleep(1)

GPIO.cleanup()
```

### Btn_Polling.py — 버튼 (polling)

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

button_pin = 15                  # GPIO 15

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

while 1:
    if GPIO.input(button_pin) == GPIO.HIGH:
        print("Button pushed!")
    time.sleep(0.1)

GPIO.cleanup()
```

### Btn_callbak.py — 버튼으로 LED 토글 (event handling)

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

button_pin = 15
led_pin = 4

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)
GPIO.setup(led_pin, GPIO.OUT)

light_on = False

def button_callback(channel):
    global light_on
    if light_on == False:
        GPIO.output(led_pin, 1)
        print("LED ON!")
    else:
        GPIO.output(led_pin, 0)
        print("LED OFF!")
    light_on = not light_on

GPIO.add_event_detect(button_pin, GPIO.RISING,
                      callback=button_callback, bouncetime=300)

while 1:
    time.sleep(0.1)

GPIO.cleanup()
```

### PWM_LED.py — LED 밝기 조정

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

led_pin = 18

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(led_pin, GPIO.OUT)

p = GPIO.PWM(led_pin, 50)        # 50Hz
p.start(0)

try:
    while 1:
        for dc in range(0, 101, 5):
            p.ChangeDutyCycle(dc)
            time.sleep(0.1)
        for dc in range(100, -1, -5):
            p.ChangeDutyCycle(dc)
            time.sleep(0.1)
except KeyboardInterrupt:
    pass

p.stop()
GPIO.cleanup()
```

### PWM_Buzzer.py — 부저 음 조정

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

bz_pin = 18

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(bz_pin, GPIO.OUT)

p = GPIO.PWM(bz_pin, 100)        # 100Hz

# 4옥타브 도~시, 5옥타브 도
Frq = [262, 294, 330, 349, 392, 440, 493, 523]
speed = 0.5

p.start(10)

try:
    while 1:
        for fr in Frq:
            p.ChangeFrequency(fr)
            time.sleep(speed)
except KeyboardInterrupt:
    pass

p.stop()
GPIO.cleanup()
```

### PWM_Servo.py — 서보모터 각도 조정

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

SERVO_PIN = 18

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(SERVO_PIN, GPIO.OUT)

servo = GPIO.PWM(SERVO_PIN, 50)  # 50Hz
servo.start(0)

try:
    while True:
        servo.ChangeDutyCycle(7.5)      # 90도
        time.sleep(1)
        servo.ChangeDutyCycle(12.5)     # 180도
        time.sleep(1)
        servo.ChangeDutyCycle(2.5)      # 0도
        time.sleep(1)
except KeyboardInterrupt:
    servo.stop()
    GPIO.cleanup()
```

### HC_SR04.py — 초음파 센서 거리 측정

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

TRIG = 23
ECHO = 24

print("Distance measurement in process")

GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)

GPIO.output(TRIG, False)
print("Waiting for sensor to settle")
time.sleep(2)

try:
    while True:
        GPIO.output(TRIG, True)          # 초음파 발사
        time.sleep(0.00001)              # 10us
        GPIO.output(TRIG, False)

        while GPIO.input(ECHO) == False:
            start = time.time()
        while GPIO.input(ECHO) == True:
            stop = time.time()

        check_time = stop - start
        distance = check_time * 34000 / 2
        print("Distance : %.1f cm" % (distance))

        time.sleep(0.4)
except KeyboardInterrupt:
    print("Measurement stopped by User")
    GPIO.cleanup()
```

### HC_SR501.py — PIR 인체감지 센서

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

led_R = 20
led_Y = 21
sensor = 4

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

GPIO.setup(led_R, GPIO.OUT)
GPIO.setup(led_Y, GPIO.OUT)
GPIO.setup(sensor, GPIO.IN)

print("PIR Ready ....")
time.sleep(5)

try:
    while True:
        if GPIO.input(sensor) == 1:
            GPIO.output(led_Y, 1)
            GPIO.output(led_R, 0)
            print("Motion Detected !")
            time.sleep(0.2)

        if GPIO.input(sensor) == 0:
            GPIO.output(led_R, 1)
            GPIO.output(led_Y, 0)
            print("Motion Not Detected !")
            time.sleep(0.2)
except KeyboardInterrupt:
    print("Stopped by User")
    GPIO.cleanup()
```

### readadc() — MCP3008 공통 함수

{: .중요 }
> 아래 SPI 실습 4개(`MCP_3008`, `LDR`, `Joystick`, `OLED`)에 **똑같이** 들어간다.

```python
spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data
```

### MCP_3008.py — 가변저항 값 읽기

```python
#-*-coding:utf-8-*-
import spidev
import time

delay = 0.5
pot_channel = 0

spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

while True:
    pot_value = readadc(pot_channel)
    print("-----------------------------")
    print("POT Value: %d" % (pot_value))
    time.sleep(delay)
```

### LDR.py — 조도 센서

```python
#-*-coding:utf-8-*-
import spidev
import time

delay = 0.5
ldr_channel = 0

spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

while True:
    ldr_value = readadc(ldr_channel)
    print("-----------------------------")
    print("LDR Value: %d" % (ldr_value))
    time.sleep(delay)
```

### Joystick.py — 조이스틱

```python
#-*-coding:utf-8-*-
import spidev
import time

delay = 0.5

sw_channel  = 0
vrx_channel = 2
vry_channel = 1

spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

while True:
    sw_val  = readadc(sw_channel)
    vrx_pos = readadc(vrx_channel)
    vry_pos = readadc(vry_channel)

    print("X : {}, Y: {}, SW: {}".format(vrx_pos, vry_pos, sw_val))
    time.sleep(delay)
```

### OLED_MCP3008_joystick.py — OLED에 조이스틱 값 출력

```python
#-*-coding:utf-8-*-
import time
import spidev
import adafruit_ssd1306
from PIL import Image, ImageDraw, ImageFont
from board import SCL, SDA
import busio

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

sw_channel  = 0
vrx_channel = 2
vry_channel = 1

spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000

# I2C interface 생성
i2c = busio.I2C(SCL, SDA)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)

display.fill(0)
display.show()

x = 0
padding = -2
y = padding

font = ImageFont.load_default()

width  = display.width
height = display.height
image = Image.new('1', (width, height))

draw = ImageDraw.Draw(image)
draw.rectangle((0, 0, width, height), outline=0, fill=0)

while True:
    sw_val  = readadc(sw_channel)
    vrx_pos = readadc(vrx_channel)
    vry_pos = readadc(vry_channel)

    print('Switch = {0:0.2f}'.format(sw_val))
    print('X-axis = {0:0.2f}'.format(vrx_pos))
    print('Y-axis = {0:0.2f}'.format(vry_pos))

    draw.text((x, y),    ' Switch = {0:0.2f}'.format(sw_val),  font=font, fill=255)
    draw.text((x, y+8),  ' X-axis = {0:0.2f}'.format(vrx_pos), font=font, fill=255)
    draw.text((x, y+16), ' Y-axis = {0:0.2f}'.format(vry_pos), font=font, fill=255)

    display.image(image)
    display.show()

    time.sleep(0.5)
```

---

## 전체 소스코드 — 기말 (6~8강)

각 강의 페이지의 [실습] 코드 그대로입니다.

### app_start.py — Hello World 웹서버 (6강)

```python
from flask import Flask                  # flask 모듈에서 Flask 클래스를 가져옴

app = Flask(__name__)                    # flask 웹서버 객체 생성

@app.route("/")                          # route 데코레이터: "/" 요청 → 아래 뷰함수 호출
def helloworld():                        # 뷰함수
    return "Hello World"                 # 웹브라우저 <body>와 </body> 사이에 삽입됨

if __name__ == "__main__":
    app.run(host="0.0.0.0")              # flask 웹서버 실행
```

### app_stary.py — 여러 URL 라우팅 (6강)

```python
from flask import Flask

app = Flask(__name__)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led/on")
def led_on():
    return "LED ON"

@app.route("/led/off")
def led_off():
    return "LED OFF"

@app.route('/user/<name>')               # route 데코레이터
def index(name):                         # 뷰함수
    return "<h1>Hello World, {}!</h1>".format(name)

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

### app_stary_led.py — Flask로 LED 제어하기 (6강)

```python
from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led/on")
def led_on():
    GPIO.output(LED, GPIO.HIGH)
    return "LED ON"

@app.route("/led/off")
def led_off():
    GPIO.output(LED, GPIO.LOW)
    return "LED OFF"

@app.route("/gpio/cleanup")
def gpio_cleanup():
    GPIO.cleanup()
    return "GPIO CLEANUP"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

### app_start_bracket.py — 산형괄호로 LED 제어 (6강)

```python
from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led/<state>")
def led(state):
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    else:
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"

@app.route("/gpio/cleanup")
def gpio_cleanup():
    GPIO.cleanup()
    return "GPIO CLEANUP"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

### app_start_query_string.py — 쿼리스트링으로 LED 제어 (6강)

```python
from flask import Flask, request
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led")
def led():
    state = request.args.get("state")    # URL 쿼리스트링으로 전달된 내용 확인
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    else:
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"

@app.route("/gpio/cleanup")
def gpio_cleanup():
    GPIO.cleanup()
    return "GPIO CLEANUP"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

### app_start_query_string_error.py — 쿼리스트링 에러 처리 (6강)

```python
from flask import Flask, request
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led")
def led():
    state = request.args.get("state", "error")   # (파라미터명, 파라미터가 없을 때 초기값)
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
    elif state == "off":
        GPIO.output(LED, GPIO.LOW)
    elif state == "error":
        return "Query string 'state' is not sent"
    else:
        return "Wrong query string is sent"
    return "LED " + state

@app.route("/gpio/cleanup")
def gpio_cleanup():
    GPIO.cleanup()
    return "GPIO CLEANUP"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

### index.py — 버튼으로 LED 제어하는 웹페이지 (6강)

```python
from flask import Flask, request
from flask import render_template
import RPi.GPIO as GPIO

LED = 4
app = Flask(__name__)
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def home():
    return render_template("index.html")    # index.html 은 templates 디렉토리 내에 있어야 함

@app.route("/led/on")
def led_on():
    try:
        GPIO.output(LED, GPIO.HIGH)
        return "ok"
    except expression as identifier:
        return "fail"

@app.route("/led/off")
def led_off():
    try:
        GPIO.output(LED, GPIO.LOW)
        return "ok"
    except expression as identifier:
        return "fail"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

### templates/index.html — 버튼으로 LED 제어하는 웹페이지 (6강)

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>HOME NETWORK</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>HOME IoT</h2>   <!-- div 태그는 웹페이지의 레이아웃(전체적인 틀)을 만들 때 사용 -->
        </div>
        <div class="main">
            <div>
                <button onclick="led_on()">LED ON</button>
            </div>
            <div>
                <button onclick="led_off()">LED OFF</button>
            </div>
        </div>
        <div id="result">
        </div>
    </div>
    <script>
        function led_on(){
            fetch("/led/on")
            .then(response => response.text())
            .then(data => {
                console.log(data);
                let result = document.querySelector("#result");
                if(data == "ok"){
                    result.innerHTML = "<h1>LED is running</h1>";
                }else{
                    result.innerHTML = "<h1>error</h1>";
                }
            });
        }
        function led_off(){
            fetch("/led/off")
            .then(response => response.text())
            .then(data => {
                console.log(data);
                let result = document.querySelector("#result");
                if(data == "ok"){
                    result.innerHTML = "<h1>LED is stopping</h1>";
                }else{
                    result.innerHTML = "<h1>error</h1>";
                }
            });
        }
    </script>
</body>
</html>
```

### static/style.css — 버튼으로 LED 제어하는 웹페이지 (6강)

```css
body {
    background-color: antiquewhite;
}
.container {
    width: 700px;
    margin: 0 auto;              /* 상하 여백: 0, 좌우 여백: auto → 가운데 정렬 */
    text-align: center;
}
.main {
    display: flex;               /* CSS의 새로운 레이아웃 방식인 flexbox 사용 */
}
.main div {
    flex: 1;
}
.main div button {
    background-color: rgb(192, 114, 114);
    width: 150px;
    height: 80px;
    border-radius: 10px;
}
```

### process.py — 프로세스 확인과 종료 (6강)

```python
from flask import Flask, request
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)                   # BOARD는 커넥터 pin 번호 사용
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/led/<state>")
def led(state):
    if(state == "on"):
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    elif(state == "off"):
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"
    else:
        return "error"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

### led.py — cron으로 LED 1분마다 실행 (6강)

```python
# -*- encoding: utf-8 -*-
import RPi.GPIO as GPIO
import time

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

try:
    num = 0
    while(True):
        time.sleep(1)
        GPIO.output(LED, GPIO.HIGH)
        time.sleep(1)
        GPIO.output(LED, GPIO.LOW)
        num = num + 1
        if(num == 5):
            GPIO.cleanup()
            break
except KeyboardInterrupt:
    GPIO.cleanup()
```

### led2.py — 부팅 시 LED 실행 (daemon) (6강)

```python
#!/usr/bin/env python
import RPi.GPIO as GPIO
import time

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

try:
    num = 0
    while(True):
        time.sleep(1)
        GPIO.output(LED, GPIO.HIGH)
        time.sleep(1)
        GPIO.output(LED, GPIO.LOW)
        num = num + 1
        if(num == 5):
            GPIO.cleanup()
            break
except KeyboardInterrupt:
    GPIO.cleanup()
```

### today_forecast.py — 파이썬으로 현재 기온 확인 (6강)

```python
# -*- encoding: utf-8 -*-
import requests
import json
from urllib.parse import unquote
from pprint import pprint

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'    # 일반 인증키(encoding)
decoded_key = unquote(encoded_key)                     # 일반 인증키(decoding)

# 요청변수(일반 인증키와 조회 날짜, 시간, 위치정보)를 이용한 초단기실황조회
params = {'serviceKey' : decoded_key, 'pageNo' : '1', 'numOfRows' : '1000', 'dataType' : 'JSON',
          'base_date' : '20261116', 'base_time' : '0600', 'nx' : '63', 'ny' : '110' }

response = requests.get(url, params=params)            # GET 방식으로 요청하여 response 를 받음

if (response.status_code >= 200) or (response.status_code < 300):   # HTTP request 가 성공한 경우
    r_dict = json.loads(response.text)    # JSON 문자열 → JSON 객체(딕셔너리)
    pprint(r_dict)                        # for debugging, pretty print of json data

    r_resultcode = r_dict["response"]["header"]['resultCode']
    r_item = r_dict["response"]["body"]["items"]["item"]

    if r_resultcode == '00':
        for item in r_item:
            if(item.get("category") == "T1H"):   # 기온(T1H)
                result = item
                break

        print(result)
        print("===================================================")
        print("Forecast date (YYMMDD): " + result['baseDate'])
        print("Forecast time (hhmm): " + result['baseTime'])
        print("Temperature (C): " + str(result['obsrValue']))
        print("===================================================")
```

### homeLED.py — 외부에서 Flask 웹서버로 LED 3개 제어 (7강)

```python
# -*- coding: utf-8 -*-
import RPi.GPIO as GPIO
from flask import Flask, render_template, request

app = Flask(__name__)                    # Flask 웹서버 객체 생성

GPIO.setwarnings(False)                  # 불필요한 warning 제거
GPIO.setmode(GPIO.BCM)                   # GPIO 핀 번호 모드 설정

# dictionary형 변수 pins 를 생성하고 GPIO 23, 24, 25 핀 설정
pins = {
    23: {'name':'RED LED', 'state': GPIO.LOW},
    24: {'name':'Yellow LED', 'state': GPIO.LOW},
    25: {'name':'Green LED', 'state': GPIO.LOW}
}

# GPIO 23, 24, 25 핀을 출력으로 설정하고 0V(GPIO.LOW)로 초기화
for pin in pins:
    GPIO.setup(pin, GPIO.OUT)
    GPIO.output(pin, GPIO.LOW)

# 웹서버의 URL 주소로 접근하면 main 함수 실행
@app.route("/")
def main():
    for pin in pins:                                 # 핀의 현재 상태 업데이트
        pins[pin]['state'] = GPIO.input(pin)
    templateData = {'pins': pins}                    # 현재 상태를 포함하는 pins 저장
    return render_template('homeLED.html', **templateData)

# URL 끝에 "/GPIO핀번호/action" 을 붙여서 접근하면 action 값에 따라 동작
@app.route("/<changePin>/<action>")
def action(changePin, action):
    changePin = int(changePin)                       # URL 로 받은 핀 번호 (문자열 → 정수)
    deviceName = pins[changePin]['name']             # 핀에 설정된 LED 이름
    if action == 'on':
        GPIO.output(changePin, GPIO.HIGH)            # 3.3V
    if action == 'off':
        GPIO.output(changePin, GPIO.LOW)             # 0V
    pins[changePin]['state'] = GPIO.input(changePin) # 상태 업데이트
    templateData = {'pins': pins}
    return render_template('homeLED.html', **templateData)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
```

### templates/homeLED.html — 외부에서 Flask 웹서버로 LED 3개 제어 (7강)

```html
<!DOCTYPE html>
<html lang='ko'>
<head>
    <meta charset="UTF-8">
    <title>GPIO TEST</title>
</head>
<body>
    <h1>웹서버 GPIO 제어</h1>
    {% for pin in pins %}
    <p>
        The {{ pins[pin].name }}
        {% if pins[pin].state == True %}
        is currently on (<a href="/{{pin}}/off">끄기</a>)
        {% else %}
        is currently off (<a href="/{{pin}}/on">켜기</a>)
        {% endif %}
    </p>
    {% endfor %}
</body>
</html>
```

### templates/homeLED.html (스타일 버전) — 버튼과 스타일을 넣은 homeLED.html (7강)

```html
<!DOCTYPE html>
<html lang='ko'>
<head>
    <meta charset="UTF-8">
    <title>GPIO TEST</title>
    <style>
        body {font-size:120%;}                                            <!--tag-->
        #main {display: table; margin: auto; padding: 0 10px 0 10px;}     <!--id-->
        .button {padding: 5px 5px 5px 5px; width: 100%; font-size: 120%;} <!--class-->
        #but1 {background-color: mistyrose;}                              <!--id-->
        #but2 {background-color: honeydew;}                               <!--id-->
    </style>
</head>
<body>
    <div id="main">
        <h2>웹서버 GPIO 제어</h2>
        {% for pin in pins %}
        <p>The {{ pins[pin].name }}
            {% if pins[pin].state == True %}
            <a href="/{{pin}}/off"><button id='but1'>끄기</button></a>
            {% else %}
            <a href="/{{pin}}/on"><button id='but2'>켜기</button></a>
            {% endif %}
        </p>
        {% endfor %}
    </div>
</body>
</html>
```

### Blink.ino — NodeMCU LED 깜빡이기 (8강)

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

### mqtt_esp8266.ino — NodeMCU 를 MQTT client 로 사용 (8강)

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

### py_mqtt_client.py — Flask 웹페이지로 NodeMCU LED 제어 (8강)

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

### templates/main.html — Flask 웹페이지로 NodeMCU LED 제어 (8강)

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

---

## 전체 소스코드 — 응용 (강의 외, 시험 대비)

강의 코드를 조금씩 바꾼 변형입니다. 라즈베리파이 `~/final` 에 같은 이름으로 있습니다.

### 05_query_two.py — 쿼리스트링 2개로 LED 3개 중 하나 제어

```python
#-*-coding:utf-8-*-

from flask import Flask, request
import RPi.GPIO as GPIO

app = Flask(__name__)
pins = [23, 24, 25]
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
for pin in pins:
    GPIO.setup(pin, GPIO.OUT, initial=GPIO.LOW)

@app.route("/led")
def led():
    pin = request.args.get("pin", "error")
    state = request.args.get("state", "error")
    if pin == "error" or state == "error":
        return "Query string is not sent"
    pin = int(pin)                         # 문자열 → 정수
    if pin not in pins:
        return "Wrong pin"
    if state == "on":
        GPIO.output(pin, GPIO.HIGH)
    elif state == "off":
        GPIO.output(pin, GPIO.LOW)
    else:
        return "Wrong state"
    return "LED {} {}".format(pin, state)

try:
    app.run(host="0.0.0.0")
finally:
    GPIO.cleanup()
```

### 02_base_time.py — 오늘 날짜/시각으로 base_date, base_time 만들기

```python
#-*-coding:utf-8-*-

from datetime import datetime, timedelta

now = datetime.now()
if now.minute < 40:                        # 초단기실황은 매시 정각 자료가 약 40분 이후 제공
    now = now - timedelta(hours=1)
base_date = now.strftime("%Y%m%d")         # 예) 20261206
base_time = now.strftime("%H00")           # 예) 1400
print("base_date =", base_date, " base_time =", base_time)
```

### lec10_quiz_weather.py — [퀴즈] 버튼으로 기온/풍속 가져오기

```python
#-*-coding:utf-8-*-

from flask import Flask, request
from flask import render_template
import requests
from urllib.parse import unquote
import json

from pprint import pprint

from datetime import datetime, timedelta

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기' # 일반 인증키(encoding)
decoded_key = unquote(encoded_key)

app = Flask(__name__)

def get_latest_items():
    now = datetime.now()
    for minus in range(0, 60, 10):
        base = now - timedelta(minutes=minus)
        params = {'serviceKey' : decoded_key, 'pageNo' : '1', 'numOfRows' : '1000', 'dataType' : 'JSON', 'base_date' : base.strftime("%Y%m%d"),
'base_time' : base.strftime("%H%M"), 'nx' : '63', 'ny' : '110' }
        response = requests.get(url, params=params)
        if (response.status_code >= 200) and (response.status_code < 300) :
            r_dict = json.loads(response.text)
            if r_dict['response']['header']['resultCode'] == '00':
                return r_dict["response"]["body"]["items"]["item"]
    return []

@app.route("/")
def home():
    return render_template("index.html") 


@app.route("/temp")
def temp():
    try:
        for item in get_latest_items():
            if(item.get("category") == "T1H"):
                result = item
                break

        return f"Date:{result['baseDate']}, Time:{result['baseTime']}, Temperture (C):{result['obsrValue']}"

    except Exception as e:
        print(e)
        return "fail"


@app.route("/wind")
def wind_speed():
    try:
        for item in get_latest_items():
            if(item.get("category") == "WSD"):
                result = item
                break

        return f"Date:{result['baseDate']}, Time:{result['baseTime']}, Wind Speed (m/s):{result['obsrValue']}"

    except Exception as e:
        print(e)
        return "fail"


if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

### lec10_quiz/templates/index.html — [퀴즈] fetch 버튼 2개

```html
<!DOCTYPE html>
<html>

<head>
    <meta charset="UTF-8">
    <title>HOMEWORK</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>

<body>
    <div class="container">
        <div class="header">
            <h2>Current Temperature and Wind Speed</h2>
            <!-- div 태그는 웹 페이지의 레이아웃(전제적인 틀)을 만들 때 사용됨-->
        </div>
        <div class="main">
            <div>
                <button onclick="get_temper()">Get Temperature</button>
            </div>
            <div>
                <button onclick="get_wind_speed()">Get Wind Speed</button>
            </div>
        </div>
        <div id="result">
        </div>
    </div>
    <script>
        function get_temper() {
            fetch("/temp")
                .then(response => response.text())
                .then(data => {
                    console.log(data);
                    let result = document.querySelector("#result");
                    result.innerHTML = "<h1>" + data + "</h1>";
                });
        }

        function get_wind_speed() {
            fetch("/wind")
                .then(response => response.text())
                .then(data => {
                    console.log(data);
                    let result = document.querySelector("#result");
                    result.innerHTML = "<h1>" + data + "</h1>";
                });
        }
    </script>
</body>

</html>
```

### 02_mqtt_sub.py — 파이썬으로 outTopic 구독

```python
#-*-coding:utf-8-*-

import paho.mqtt.client as mqtt

def on_connect(client, userdata, flags, rc):
    print("connected, rc =", rc)
    client.subscribe("outTopic")

def on_message(client, userdata, msg):
    print(msg.topic, msg.payload.decode())

mqttc = mqtt.Client()
mqttc.on_connect = on_connect
mqttc.on_message = on_message
mqttc.connect('localhost', 1883, 60)
try:
    mqttc.loop_forever()
except KeyboardInterrupt:
    mqttc.disconnect()
```

### 03_mqtt_pub.py — 파이썬으로 한 번 게시

```python
#-*-coding:utf-8-*-

import sys
import time
import paho.mqtt.client as mqtt

topic = sys.argv[1] if len(sys.argv) > 1 else "inTopic"
msg = sys.argv[2] if len(sys.argv) > 2 else "1"

mqttc = mqtt.Client()                    # 경고 없애려면 mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)
mqttc.connect("localhost", 1883, 60)     # broker = 이 RPi (다른 기기면 IP)
mqttc.loop_start()
mqttc.publish(topic, msg)                # 게시
print("publish", topic, msg)
time.sleep(0.5)                          # 실제로 나갈 시간
mqttc.loop_stop()
mqttc.disconnect()
```

### 06_mqtt_sub_led.py — 구독한 메시지로 RPi LED 토글

```python
#-*-coding:utf-8-*-

import RPi.GPIO as GPIO
import paho.mqtt.client as mqtt

LED = 20
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

led_on = False


def on_connect(client, userdata, flags, rc):
    print("connected, rc =", rc)
    client.subscribe("button")


def on_message(client, userdata, msg):
    global led_on
    text = msg.payload.decode()
    if text == "on":
        led_on = True
    elif text == "off":
        led_on = False
    else:                               # "pressed" 등 → 토글
        led_on = not led_on
    GPIO.output(LED, led_on)
    print(msg.topic, text, "→ LED", "ON" if led_on else "OFF")


mqttc = mqtt.Client()
mqttc.on_connect = on_connect
mqttc.on_message = on_message
mqttc.connect("localhost", 1883, 60)

try:
    mqttc.loop_forever()                # 여기서 계속 대기하며 메시지 처리
except KeyboardInterrupt:
    pass
finally:
    mqttc.disconnect()
    GPIO.cleanup()
```

### 03_button_led.ino — NodeMCU 버튼으로 LED 토글

```cpp
int button_pin = D1;
int led_pin = D0;
bool light_on = false;            // 현재 LED 상태
int last_state = HIGH;            // 직전 버튼 값 (PULLUP 이라 안 누름 = HIGH)

void setup() {
  pinMode(button_pin, INPUT_PULLUP);   // 내부 pull-up → 버튼 반대쪽은 GND 에 연결
  pinMode(led_pin, OUTPUT);
  Serial.begin(115200);
}

void loop() {
  int now_state = digitalRead(button_pin);
  if (last_state == HIGH && now_state == LOW) {   // HIGH → LOW 바뀌는 순간 = 누른 순간 (파이썬의 FALLING)
    light_on = !light_on;                          // 파이썬 not 과 같음
    digitalWrite(led_pin, light_on ? HIGH : LOW);
    Serial.println(light_on ? "LED ON!" : "LED OFF!");
    delay(200);                                    // bouncetime 대신 (채터링 무시)
  }
  last_state = now_state;
  delay(10);
}

// [RPi 처럼 외부 pull-down 저항을 쓰는 경우]
//   pinMode(button_pin, INPUT);  안 누름 LOW, 누름 HIGH  → 조건을 (last_state == LOW && now_state == HIGH) 로
```

### 04_analog_a0.ino — NodeMCU A0 아날로그 읽기

```cpp
int led_pin = D0;

void setup() {
  pinMode(led_pin, OUTPUT);
  Serial.begin(115200);           // 시리얼 모니터 속도도 115200 으로 맞추기
}

void loop() {
  int value = analogRead(A0);     // 0 ~ 1023  (파이썬 readadc(0) 과 같은 역할)
  Serial.print("A0 Value: ");
  Serial.println(value);

  if (value >= 500) {
    digitalWrite(led_pin, HIGH);
  } else {
    digitalWrite(led_pin, LOW);
  }
  delay(500);                     // 0.5초 (ms 단위!)
}
```

### 07_mqtt_led_onoff.ino — "on"/"off" 문자열로 외부 LED 제어

```cpp
#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";
const char* password = "ad123456789!";
const char* mqtt_server = "192.168.137.76";

int led_pin = D0;

WiFiClient espClient;
PubSubClient client(espClient);

void setup_wifi() {
  delay(10);
  Serial.print("Connecting to ");
  Serial.println(ssid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("");
  Serial.println("WiFi connected");
}

void callback(char* topic, byte* payload, unsigned int length) {
  String text = "";                         // payload(byte 배열) → String 으로 모으기
  for (int i = 0; i < length; i++) {
    text += (char)payload[i];
  }
  Serial.print("Message arrived [");
  Serial.print(topic);
  Serial.print("] ");
  Serial.println(text);

  if (text == "on" || text == "1") {        // String 은 == 로 비교 가능
    digitalWrite(led_pin, HIGH);
    client.publish("outTopic", "LED is ON");
  } else if (text == "off" || text == "0") {
    digitalWrite(led_pin, LOW);
    client.publish("outTopic", "LED is OFF");
  } else {
    client.publish("outTopic", "wrong message");
  }
}

void reconnect() {
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
      client.subscribe("inTopic");
    } else {
      Serial.print("failed, rc=");
      Serial.println(client.state());
      delay(5000);
    }
  }
}

void setup() {
  pinMode(led_pin, OUTPUT);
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
}
```

---

## 실행 / 설치 명령어

```bash
$ python LED_Blink.py                            # 실행 (VSCode에서는 F5)

$ sudo raspi-config                              # SPI / I2C / VNC 활성화
$ sudo reboot

$ sudo apt-get install python3-spidev            # SPI 라이브러리

$ python3 -m venv .venv                          # 가상환경 생성
$ source .venv/bin/activate
$ pip3 install spidev
$ pip3 install adafruit-circuitpython-ssd1306
$ pip3 install pillow
$ deactivate

$ ls /dev/i2c*                                   # I2C 디바이스 확인
$ i2cdetect -y 1                                 # I2C 주소 확인 (OLED = 0x3c)

# ---- 기말 (6~8강) ----
$ mkdir Flask && cd Flask                        # Flask 가상환경
$ python -m venv .venv
$ source .venv/bin/activate
$ pip install flask
$ pip install requests                           # 공공데이터 API
$ pip install paho-mqtt                          # MQTT client
$ python app_start.py                            # http://<RPi IP>:5000

$ python process.py &                            # background 실행
$ nohup python process.py &                      # 터미널 닫아도 계속 실행
$ ps -ef | grep process.py                       # PID 확인
$ sudo netstat -nlpt                             # 포트(5000) 쓰는 프로세스 확인
$ kill PID                                       # 종료 (안 되면 kill -9 PID)

$ chmod +x led.py                                # 실행 권한 (첫 줄 #!/usr/bin/env python)
$ crontab -e                                     # * * * * * python /home/pi/webapps/ch06/cron/led.py
$ crontab -l                                     # 목록
$ crontab -r                                     # 전부 삭제
$ sudo vi /etc/rc.local                          # fi 와 exit 0 사이: python /home/pi/.../led2.py &
$ sudo chmod +x /etc/rc.local

$ sudo vi /etc/dhcpcd.conf                       # 고정 IP (static ip_address=...)

$ sudo apt-get install mosquitto mosquitto-clients
$ sudo service mosquitto status                  # active (running)
$ sudo service mosquitto restart
$ sudo vi /etc/mosquitto/mosquitto.conf          # bind_address 0.0.0.0 / allow_anonymous true
$ sudo ufw allow 1883
$ mosquitto_sub -d -t outTopic                   # 구독
$ mosquitto_pub -d -t inTopic -m "1"             # 게시
```

# 실기 치트시트

시험장에서 **머리에서 바로 꺼내 써야 하는 것**만 모았습니다.

## 1. 기본 템플릿 (이것만 외우면 절반)

```python
#-*-coding:utf-8-*-
import RPi.GPIO as GPIO
import time

PIN = 4

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(PIN, GPIO.OUT)

try:
    while True:
        GPIO.output(PIN, 1)
        time.sleep(1)
        GPIO.output(PIN, 0)
        time.sleep(1)
except KeyboardInterrupt:
    pass

GPIO.cleanup()
```

{: .중요 }
> 순서는 항상 **setwarnings → setmode → setup → (동작) → cleanup**.
> `try/except KeyboardInterrupt`로 감싸야 Ctrl+C 로 깔끔히 빠져나온다.

---

## 2. 입력 (버튼)

### Polling

```python
GPIO.setup(BTN, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

while 1:
    if GPIO.input(BTN) == GPIO.HIGH:
        print("Button pushed!")
    time.sleep(0.1)
```

### Event handling

```python
def button_callback(channel):
    global light_on
    ...

GPIO.add_event_detect(BTN, GPIO.RISING,
                      callback=button_callback, bouncetime=300)

while 1:
    time.sleep(0.1)
```

| | pull-down | pull-up |
|---|---|---|
| 안 누름 | **0** | **1** |
| 누름 | **1** | **0** |

---

## 3. PWM

```python
p = GPIO.PWM(18, 50)        # 핀, 주파수(Hz)
p.start(0)                  # 초기 duty cycle
p.ChangeDutyCycle(dc)       # 0 ~ 100
p.ChangeFrequency(freq)
p.stop()
```

| 용도 | 핀 | 주파수 | 조정 대상 |
|---|---|---|---|
| LED 밝기 | GPIO 18 | **50Hz** | **Duty cycle** |
| 부저 음 | GPIO 18 | **100Hz** 시작 | **Frequency** |
| 서보 각도 | GPIO 18 | **50Hz** | **Duty cycle** |

**서보 각도** — 0° = **2.5**, 90° = **7.5**, 180° = **12.5**

**음계** — 262, 294, 330, 349, 392, 440, 493, 523 (도레미파솔라시도)

---

## 4. SPI / MCP3008

```python
import spidev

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

{: .시험 }
> `readadc`는 **토씨 하나 안 틀리고** 쓸 수 있어야 한다. 실습 9~12에 전부 똑같이 등장한다.

---

## 5. 핀 번호 (BCM)

| 용도 | 핀 |
|---|---|
| **I2C** | SDA = **GPIO2**, SCL = **GPIO3** |
| **SPI** | MOSI = **GPIO10**, MISO = **GPIO9**, SCLK = **GPIO11**, CE0 = **GPIO8** |
| **PWM** | **GPIO18** |
| **UART** | TXD = GPIO14, RXD = GPIO15 |

### 실습별 사용 핀

| 실습 | 핀 |
|---|---|
| LED Blink | GPIO 4 |
| 버튼 | GPIO 15 (+ LED GPIO 4) |
| PWM 전부 | GPIO 18 |
| 초음파 HC-SR04 | TRIG **23**, ECHO **24** |
| PIR HC-SR501 | 센서 **4**, LED R **20**, LED Y **21** |

---

## 6. 계산 공식

| 항목 | 공식 |
|---|---|
| 옴의 법칙 | `V = I × R` |
| 직렬 합성저항 | `Rt = R1 + R2` |
| 병렬 합성저항 | `1/R = 1/R1 + 1/R2` |
| LED 보호저항 | `R = (전원V − V_F) / I_F` → 5V·2V·20mA 면 **150Ω** |
| 초음파 거리 | `거리 = 34000(cm/s) × 걸린시간 / 2` |
| 전압 분배 (5V→3.3V) | 1kΩ + 2kΩ, `Vout = 5 − 1000 × (5/3000) = 3.33V` |
| ADC → 전압 | `아날로그 = (디지털 × 3.3) / 1023` |
| 전압 → ADC | `디지털 = (아날로그 / 3.3) × 1023` |

---

## 7. 자주 쓰는 리눅스 명령어

```bash
$ sudo apt-get update && sudo apt-get upgrade   # 패키지 업데이트
$ sudo raspi-config                             # SPI / I2C / VNC 활성화
$ sudo reboot

$ mkdir -p webapps/ch01                         # 하위 디렉토리까지 생성
$ rm -rf dir                                    # 디렉토리 삭제
$ cp -r src dst                                 # 디렉토리 복사
$ tail -f log.txt                               # 실시간 로그
$ ps -ef                                        # 전체 프로세스
$ kill -9 PID                                   # 강제 종료

$ ls /dev/i2c*                                  # I2C 디바이스 확인
$ i2cdetect -y 1                                # I2C 주소 확인 (OLED = 0x3c)
$ python LED_Blink.py                           # 실행
```

### 가상환경

```bash
$ python3 -m venv .venv
$ source .venv/bin/activate
$ pip3 install spidev
$ deactivate
```

---

## 8. 자주 틀리는 것

{: .주의 }
> - **BOARD vs BCM** — 5강 실습은 전부 **BCM**
> - 초음파 거리에서 **÷2 빠뜨림**
> - **MISO↔DOUT, MOSI↔DIN** 교차 연결
> - `GPIO.cleanup()` 빠뜨림
> - callback 함수 안 **`global` 빠뜨림**
> - 서보/LED는 duty cycle, **부저는 frequency**
> - HC-SR04의 Echo는 **5V → 전압분배 필수**

---

# 기말 범위 (6~8강)

## 9. Flask 기본 템플릿

```python
#-*-coding:utf-8-*-
from flask import Flask, request, render_template
import RPi.GPIO as GPIO

app = Flask(__name__)
LED = 4
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def home():
    return render_template("index.html")      # templates/index.html

@app.route("/led/<state>")                    # /led/on, /led/off
def led(state):
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
    elif state == "off":
        GPIO.output(LED, GPIO.LOW)
    else:
        return "Wrong state"
    return "LED " + state

if __name__ == "__main__":
    try:
        app.run(host="0.0.0.0")                # 포트 5000
    finally:
        GPIO.cleanup()
```

{: .중요 }
> - `app.run()` 은 그 자리에서 **멈춰 있음** → GPIO 설정은 **위에**, `cleanup` 은 **finally** 에
> - 접속: `http://<RPi IP>:5000/led/on`

### URL 로 값 받는 3가지

| 방식 | URL | 코드 |
|---|---|---|
| 고정 | `/led/on` | `@app.route("/led/on")` 를 on/off 따로 |
| **산형괄호** | `/led/on` | `@app.route("/led/<state>")` + `def led(state):` |
| **쿼리스트링** | `/led?state=on` | `state = request.args.get("state", "error")` |

```python
@app.route("/led")
def led():
    state = request.args.get("state", "error")   # 없으면 "error"
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
    elif state == "off":
        GPIO.output(LED, GPIO.LOW)
    elif state == "error":
        return "Query string is not sent"
    else:
        return "Wrong query string is sent"
    return "LED " + state
```

{: .주의 }
> 쿼리스트링 값은 **항상 문자열** → 핀 번호로 쓰려면 **`int(pin)`**. 파라미터 2개면 `/led?pin=23&state=on`

---

## 10. HTML + fetch (페이지 이동 없이 LED 제어)

```
프로젝트/
├── index.py
├── templates/index.html       ← render_template 이 여기서 찾음
└── static/style.css           ← url_for('static', filename='style.css')
```

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
    <button onclick="led_on()">LED ON</button>
    <button onclick="led_off()">LED OFF</button>
    <div id="result"></div>
    <script>
        function led_on() {
            fetch("/led/on")
                .then(response => response.text())
                .then(data => {
                    let result = document.querySelector("#result");
                    result.innerHTML = "<h1>" + data + "</h1>";
                });
        }
        function led_off() {
            fetch("/led/off")
                .then(response => response.text())
                .then(data => {
                    document.querySelector("#result").innerHTML = "<h1>" + data + "</h1>";
                });
        }
    </script>
</body>
</html>
```

{: .시험 }
> **센서 값 보여주기**도 같은 구조: Flask 함수가 `return str(값)` → `fetch("/distance")` → `#result` 에 표시

---

## 11. Jinja2 (homeLED)

```python
pins = {
    23: {'name': 'RED LED',    'state': GPIO.LOW},
    24: {'name': 'Yellow LED', 'state': GPIO.LOW},
    25: {'name': 'Green LED',  'state': GPIO.LOW},
}
templateData = {'pins': pins}
return render_template('homeLED.html', **templateData)
```

```html
{% for pin in pins %}
<p>{{ pins[pin].name }}
    {% if pins[pin].state == True %}
        is currently on (<a href="/{{pin}}/off">turn off</a>)
    {% else %}
        is currently off (<a href="/{{pin}}/on">turn on</a>)
    {% endif %}
</p>
{% endfor %}
```

| 문법 | 의미 |
|---|---|
| `{{ 값 }}` | 출력 |
| `{% 문장 %}` | for / if 같은 제어문 (`{% endfor %}`, `{% endif %}` 로 닫기) |

---

## 12. MQTT

### paho 게시 (Flask 와 함께)

```python
import paho.mqtt.client as mqtt
mqttc = mqtt.Client()

@app.route('/LED/<action>')
def action(action):
    if action == 'on':
        mqttc.publish('inTopic', '1')
    if action == 'off':
        mqttc.publish('inTopic', '0')
    return "LED " + action

if __name__ == "__main__":
    mqttc.connect('localhost', 1883, 60)
    mqttc.loop_start()
    app.run(host='0.0.0.0', debug=False)
```

### paho 구독

```python
def on_connect(client, userdata, flags, rc):
    client.subscribe("outTopic")

def on_message(client, userdata, msg):
    text = msg.payload.decode()               # bytes → 문자열
    print(msg.topic, text)

mqttc = mqtt.Client()
mqttc.on_connect = on_connect
mqttc.on_message = on_message
mqttc.connect('localhost', 1883, 60)
mqttc.loop_forever()
```

### 터미널

```bash
$ mosquitto_sub -d -t outTopic                # 구독
$ mosquitto_pub -d -t inTopic -m "1"          # 게시 (-t 토픽, -m 메시지)
$ sudo service mosquitto restart
```

| 항목 | 값 |
|---|---|
| broker | 라즈베리파이 **Mosquitto** |
| 포트 | **1883** |
| NodeMCU 구독 / 게시 | **inTopic** / **outTopic** |
| 외부 접속 허용 | `bind_address 0.0.0.0`, `allow_anonymous true`, `sudo ufw allow 1883` |
| `connect` 인자 | (주소, 포트, **keepalive** 초) |

---

## 13. NodeMCU (아두이노)

```cpp
int led_pin = D0;

void setup() {
  pinMode(led_pin, OUTPUT);
  Serial.begin(115200);
}

void loop() {
  digitalWrite(led_pin, HIGH);
  delay(2000);                    // ms!
  digitalWrite(led_pin, LOW);
  delay(1000);
}
```

### mqtt_esp8266 에서 고칠 곳

```cpp
const char* ssid = "핫스팟 이름";
const char* password = "핫스팟 암호";
const char* mqtt_server = "라즈베리파이 IP";

void callback(char* topic, byte* payload, unsigned int length) {
  if ((char)payload[0] == '1') {
    digitalWrite(BUILTIN_LED, LOW);   // 내장 LED 는 LOW 가 켜짐
  } else {
    digitalWrite(BUILTIN_LED, HIGH);
  }
}
// reconnect() 안: client.subscribe("inTopic");
// loop() 안:      client.publish("outTopic", msg);  2초마다
```

| 순서 | 할 일 |
|---|---|
| 1 | Tools > Board > **NodeMCU 1.0 (ESP-12E Module)** |
| 2 | Tools > **Port** > COM# (CH340) |
| 3 | **확인**(컴파일) → **업로드** |
| 4 | 시리얼 모니터 **115200** |

---

## 14. 프로세스 / cron / rc.local

```bash
$ python process.py &              # background
$ nohup python process.py &        # 터미널 종료 후에도 실행
$ ps -ef | grep process.py         # PID 확인
$ sudo netstat -nlpt               # 5000 포트 쓰는 PID
$ kill -9 PID
```

```bash
#!/usr/bin/env python              # 파일 첫 줄 (shebang)
$ chmod +x led.py                  # 실행 권한
$ crontab -e
* * * * * python /home/pi/webapps/ch06/cron/led.py      # 분 시 일 월 요일
```

```bash
$ sudo vi /etc/rc.local
# ... fi 와 exit 0 사이에:
python /home/pi/.../led2.py &      # 반드시 & (안 붙이면 부팅이 멈춤)
exit 0
$ sudo chmod +x /etc/rc.local
```

| crontab | 의미 |
|---|---|
| `* * * * *` | 1분마다 |
| `*/10 * * * *` | 10분마다 |
| `0 2 * * *` | 매일 02:00 |
| `0 8 * * 1-5` | 평일 08:00 |

---

## 15. 공공데이터 API (초단기실황)

```python
import requests, json
from urllib.parse import unquote

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'
decoded_key = unquote(encoded_key)
params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000', 'dataType': 'JSON',
          'base_date': '20261206', 'base_time': '0600', 'nx': '63', 'ny': '110'}

response = requests.get(url, params=params)
if 200 <= response.status_code < 300:
    r_dict = json.loads(response.text)
    if r_dict['response']['header']['resultCode'] == '00':
        for item in r_dict['response']['body']['items']['item']:
            if item.get('category') == 'T1H':
                print('기온:', item['obsrValue'])
```

| 코드 | 의미 | 코드 | 의미 |
|---|---|---|---|
| **T1H** | 기온 ℃ | **REH** | 습도 % |
| **RN1** | 1시간 강수량 mm | **PTY** | 강수형태 |
| UUU / VVV | 동서 / 남북 바람성분 | VEC | 풍향 deg |
| **WSD** | 풍속 m/s | | |

```python
from datetime import datetime, timedelta
now = datetime.now()
if now.minute < 40:                      # 정각 자료는 40분 이후 제공
    now = now - timedelta(hours=1)
base_date = now.strftime("%Y%m%d")
base_time = now.strftime("%H00")
```

---

## 16. 포트 / 네트워크

| 항목 | 값 |
|---|---|
| Flask 기본 | **5000** |
| HTTP / HTTPS | 80 / 443 |
| SSH | **22** |
| MQTT | **1883** |
| Well-known / Registered / Dynamic | 0~1023 / 1024~49151 / 49152~65535 |
| 사설 IP | 10.x.x.x, 172.16~31.x.x, **192.168.x.x** |
| 고정 IP 설정 파일 | **/etc/dhcpcd.conf** |
| 외부 접속 | 공유기 **포트포워딩** (외부 포트 → RPi IP:5000) |

---

## 17. 자주 틀리는 것 (기말)

{: .주의 }
> - `app.run(host="0.0.0.0")` 의 **host 빠뜨림** → 다른 기기에서 접속 안 됨
> - HTML 은 **templates/**, CSS 는 **static/** (폴더 이름 오타)
> - `request.args.get` 값은 **문자열** (`int()` 필요)
> - `Address already in use` → 이전 Flask 가 살아 있음 → `ps -ef | grep` → `kill`
> - `rc.local` 명령 끝 **`&`** 빠뜨림, `exit 0` **위에** 적기
> - cron 은 **절대 경로**, shebang + `chmod +x`
> - API `status_code` 조건은 **and** (`or` 는 항상 참), `base_date` 는 **오늘**
> - MQTT `payload` 는 **bytes** → `.decode()` / 아두이노는 `(char)payload[0]`
> - 내장 LED **LOW = 켜짐**, 외부 LED 는 HIGH = 켜짐
> - 아두이노 `delay` 는 **ms**, 핫스팟은 **2.4GHz**
> - `connect → loop_start → app.run` 순서 (`app.run` 이 맨 마지막)

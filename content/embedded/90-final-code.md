# 기말 코드 전체 (~/final)

라즈베리파이 `~/final` 에 넣어 둔 코드 전부를 한 페이지로 모았습니다. 시험장에서는 Pi 터미널에서 `cat ~/final/00_INDEX.py | less` 로 시작합니다. API 키는 이 페이지에선 `여기에_일반인증키(Encoding)_붙여넣기` 로 비워 두었고, Pi 에는 채워져 있습니다.

````sh
cd ~/final
cat 00_INDEX.py | less       # 문제 키워드 → 파일 지도
head -n 6 */*.py             # 모든 파일의 기능/핀/URL/키워드
grep -rl "초음파" .           # 단어로 파일 찾기
~/final/py 파일.py            # 모든 모듈이 깔린 파이썬으로 실행
````

## 문제 키워드 → 파일

**GPIO 기본** 

| 문제 키워드 | 파일 |
|---|---|
| LED 깜빡 / 1Hz / n번 반복 | [`10_sensor/01_led_blink.py`](#f-10-sensor-01-led-blink-py) (BOARD 모드: 02_led_blink_board.py) |
| 버튼 눌림 확인 (while 폴링) | [`10_sensor/03_btn_polling.py`](#f-10-sensor-03-btn-polling-py)  |
| 버튼 누를 때마다 토글 / callback | [`10_sensor/04_btn_callback.py`](#f-10-sensor-04-btn-callback-py) ★ global 필수 |
| LED 밝기 / PWM / 듀티비 | [`10_sensor/05_pwm_led.py`](#f-10-sensor-05-pwm-led-py)  |
| 부저 / 음계 / 주파수 | [`10_sensor/06_pwm_buzzer.py`](#f-10-sensor-06-pwm-buzzer-py)  |
| 서보 / 각도 | [`10_sensor/07_pwm_servo.py`](#f-10-sensor-07-pwm-servo-py)  |
| 초음파 / 거리 / cm | [`10_sensor/08_ultrasonic.py`](#f-10-sensor-08-ultrasonic-py)  |
| PIR / 인체 감지 | [`10_sensor/09_pir.py`](#f-10-sensor-09-pir-py)  |
| 가변저항 / MCP3008 / ADC | [`10_sensor/10_mcp3008_pot.py`](#f-10-sensor-10-mcp3008-pot-py)  |
| 조도 / LDR / 밝기 센서 | [`10_sensor/11_ldr.py`](#f-10-sensor-11-ldr-py)  |
| 조이스틱 X Y SW | [`10_sensor/12_joystick.py`](#f-10-sensor-12-joystick-py)  |
| OLED 에 센서 값 | [`10_sensor/13_oled_joystick.py`](#f-10-sensor-13-oled-joystick-py)  |
| OLED 에 글자만 / oled_show 함수 | [`10_sensor/14_oled_text.py`](#f-10-sensor-14-oled-text-py)  |

**기출 — 조합 문제는 여기부터 보기** 

| 문제 키워드 | 파일 |
|---|---|
| 조이스틱 → OLED, SW ON | [`20_past_exam/mid1_joystick_oled.py`](#f-20-past-exam-mid1-joystick-oled-py)  |
| 버튼 토글 + LDR ≥ 500 LED 깜빡 | [`20_past_exam/mid2_button_ldr_led.py`](#f-20-past-exam-mid2-button-ldr-led-py)  |
| 버튼 → 거리 측정 → OLED &lt; 10cm | [`20_past_exam/mid3_button_distance_oled.py`](#f-20-past-exam-mid3-button-distance-oled-py)  |
| 날씨 버튼(기온/풍속) 웹 | [`20_past_exam/lec10_quiz/`](#f-20-past-exam-lec10-quiz-lec10-quiz-weather-py) (폴더째 cp -r) |

**Flask 기본** 

| 문제 키워드 | 파일 |
|---|---|
| Hello / 라우팅 / &lt;name&gt; | [`01_flask_basic/01_hello.py`](#f-01-flask-basic-01-hello-py)  |
| /led/on, /led/off 고정 URL | [`01_flask_basic/02_led_fixed.py`](#f-01-flask-basic-02-led-fixed-py)  |
| /led/&lt;state&gt; 동적 | [`01_flask_basic/03_led_dynamic.py`](#f-01-flask-basic-03-led-dynamic-py)  |
| ?state=on 쿼리스트링 | [`01_flask_basic/04_led_query.py`](#f-01-flask-basic-04-led-query-py)  |
| ?pin=&state= 두 개 | [`01_flask_basic/05_query_two.py`](#f-01-flask-basic-05-query-two-py)  |

**Flask + HTML** 

| 문제 키워드 | 파일 |
|---|---|
| 버튼 → fetch → 결과 표시 | [`02_flask_html/01_index_fetch.py`](#f-02-flask-html-01-index-fetch-py) (+ templates/index.html, static/style.css) |
| LED 여러 개 표 / Jinja for | [`02_flask_html/02_homeLED.py`](#f-02-flask-html-02-homeled-py) (+ templates/homeLED.html) |

**Flask + 센서** 

| 문제 키워드 | 파일 |
|---|---|
| 버튼 상태 웹 | [`03_flask_sensor/01_button_web.py`](#f-03-flask-sensor-01-button-web-py)  |
| PWM 밝기 웹 /pwm/&lt;duty&gt; | [`03_flask_sensor/02_pwm_web.py`](#f-03-flask-sensor-02-pwm-web-py)  |
| 거리 웹 /distance | [`03_flask_sensor/03_distance_web.py`](#f-03-flask-sensor-03-distance-web-py)  |
| ADC(LDR/가변저항) 웹 | [`03_flask_sensor/04_adc_web.py`](#f-03-flask-sensor-04-adc-web-py)  |
| 물리 버튼 토글 + 웹 상태 | [`03_flask_sensor/06_button_toggle_web.py`](#f-03-flask-sensor-06-button-toggle-web-py)  |

**MQTT** (RPi = 브로커 mosquitto, localhost:1883)

| 문제 키워드 | 파일 |
|---|---|
| 웹 /LED/on → NodeMCU LED | [`04_mqtt/01_flask_mqtt.py`](#f-04-mqtt-01-flask-mqtt-py) (+ main.html)  ★ 강의 원본 |
| 구독해서 출력 (sub) | [`04_mqtt/02_mqtt_sub.py`](#f-04-mqtt-02-mqtt-sub-py)  |
| 한 번 게시 (pub) | [`04_mqtt/03_mqtt_pub.py`](#f-04-mqtt-03-mqtt-pub-py)  |
| RPi 버튼 → NodeMCU LED | [`04_mqtt/04_button_to_nodemcu.py`](#f-04-mqtt-04-button-to-nodemcu-py)  |
| NodeMCU 센서값 → RPi 웹 | [`04_mqtt/05_mqtt_sub_web.py`](#f-04-mqtt-05-mqtt-sub-web-py)  |
| NodeMCU 버튼 → RPi LED | [`04_mqtt/06_mqtt_sub_led.py`](#f-04-mqtt-06-mqtt-sub-led-py)  |

**아두이노 NodeMCU** (.ino 는 같은 이름 폴더 안에 있어야 열림)

| 문제 키워드 | 파일 |
|---|---|
| Blink | [`07_arduino/01_blink/`](#f-07-arduino-01-blink-01-blink-ino)  |
| MQTT 강의 예제 (inTopic/outTopic) | [`07_arduino/02_mqtt_esp8266/`](#f-07-arduino-02-mqtt-esp8266-02-mqtt-esp8266-ino) ★ 강의 원본 |
| 버튼 → LED 토글 | [`07_arduino/03_button_led/`](#f-07-arduino-03-button-led-03-button-led-ino)  |
| A0 아날로그 읽기 | [`07_arduino/04_analog_a0/`](#f-07-arduino-04-analog-a0-04-analog-a0-ino)  |
| A0 값 → sensor 토픽 | [`07_arduino/05_mqtt_a0_publish/`](#f-07-arduino-05-mqtt-a0-publish-05-mqtt-a0-publish-ino) ↔ 04_mqtt/05_mqtt_sub_web.py |
| 버튼 → button 토픽 | [`07_arduino/06_mqtt_button_publish/`](#f-07-arduino-06-mqtt-button-publish-06-mqtt-button-publish-ino) ↔ 04_mqtt/06_mqtt_sub_led.py |
| "on"/"off" 문자열로 LED | [`07_arduino/07_mqtt_led_onoff/`](#f-07-arduino-07-mqtt-led-onoff-07-mqtt-led-onoff-ino)  |

**API** 

| 문제 키워드 | 파일 |
|---|---|
| 기상청 기온 한 번 출력 | [`05_api/01_today_forecast.py`](#f-05-api-01-today-forecast-py)  |
| base_date / base_time 만들기 | [`05_api/02_base_time.py`](#f-05-api-02-base-time-py)  |
| 기온/풍속/습도 버튼 웹 | [`05_api/03_weather_buttons.py`](#f-05-api-03-weather-buttons-py) (+ weather.html) |
| API 키 | `grep -rn "encoded_key" ~/final/05_api   (Pi 에는 이미 채워져 있음)` |

**프로세스 / 자동실행** 

| 문제 키워드 | 파일 |
|---|---|
| & 백그라운드 / ps / kill | [`06_process_cron/01_process.py`](#f-06-process-cron-01-process-py)  |
| cron / rc.local LED | [`06_process_cron/02_cron_led.py`](#f-06-process-cron-02-cron-led-py)  |

**조각 코드** 함수 하나만 필요할 때 → snippets.py  (grep -n "^# ──" snippets.py)

## 폴더 목록

| 폴더 | 내용 |
|---|---|
| [`01_flask_basic/`](#f-01-flask-basic) | Flask 라우팅: 고정 URL, &lt;var&gt;, 쿼리스트링 |
| [`02_flask_html/`](#f-02-flask-html) | Flask + HTML: templates/static, fetch 버튼, Jinja for |
| [`03_flask_sensor/`](#f-03-flask-sensor) | Flask + 센서: 버튼, PWM, 초음파, ADC, 대시보드, 토글, OLED |
| [`04_mqtt/`](#f-04-mqtt) | MQTT: paho pub/sub, Flask ↔ NodeMCU, 버튼 ↔ LED |
| [`05_api/`](#f-05-api) | 기상청 초단기실황 API (T1H / WSD / REH) |
| [`06_process_cron/`](#f-06-process-cron) | 백그라운드 실행, ps/kill, cron / rc.local |
| [`07_arduino/`](#f-07-arduino) | NodeMCU(ESP8266) 아두이노 스케치 |
| [`10_sensor/`](#f-10-sensor) | 중간 범위 GPIO 센서 |
| [`20_past_exam/`](#f-20-past-exam) | 기출: Lec7·Lec10 퀴즈, 중간고사 3문항 |
| [`snippets.py`](#f-snippets-py) | 함수 조각 모음 (실행하지 않음) |
| [`00_INDEX.py`](#f-00-index-py) | 시험 때 먼저 여는 지도 (원문) |

## 01_flask_basic — Flask 라우팅: 고정 URL, <var>, 쿼리스트링 {#f-01-flask-basic}

### 01_hello.py {#f-01-flask-basic-01-hello-py}

`~/final/01_flask_basic/01_hello.py`

| 항목 | 내용 |
|---|---|
| **기능** | Flask 기본 Hello World + 고정 라우팅 + URL 변수(&lt;name&gt;) |
| **URL** | /  /led/on  /led/off  /user/&lt;name&gt; |
| **키워드** | flask 기본 hello 웹서버 시작 app.run 라우팅 route 이름 출력 |
| **실행** | ~/final/py 01_hello.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: Flask 기본 Hello World + 고정 라우팅 + URL 변수(<name>)
# 핀:   -
# URL:  /  /led/on  /led/off  /user/<name>
# 키워드: flask 기본 hello 웹서버 시작 app.run 라우팅 route 이름 출력
# 실행: ~/final/py 01_hello.py   (종료 Ctrl+C)
# (정리 파일의 ex_hello 에서 자동 생성)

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

@app.route('/user/<name>')
def index(name):
    return "<h1>Hello World, {}!</h1>".format(name)

app.run(host="0.0.0.0")
````

### 02_led_fixed.py {#f-01-flask-basic-02-led-fixed-py}

`~/final/01_flask_basic/02_led_fixed.py`

| 항목 | 내용 |
|---|---|
| **기능** | 고정 URL 로 LED 켜기/끄기 |
| **핀** | LED 4 |
| **URL** | /led/on  /led/off  /gpio/cleanup |
| **키워드** | LED 켜기 끄기 고정 URL 라우팅 GPIO.output cleanup |
| **실행** | ~/final/py 02_led_fixed.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 고정 URL 로 LED 켜기/끄기
# 핀:   LED 4
# URL:  /led/on  /led/off  /gpio/cleanup
# 키워드: LED 켜기 끄기 고정 URL 라우팅 GPIO.output cleanup
# 실행: ~/final/py 02_led_fixed.py   (종료 Ctrl+C)
# (정리 파일의 ex_led_fixed 에서 자동 생성)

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

app.run(host="0.0.0.0")
````

### 03_led_dynamic.py {#f-01-flask-basic-03-led-dynamic-py}

`~/final/01_flask_basic/03_led_dynamic.py`

| 항목 | 내용 |
|---|---|
| **기능** | 동적 라우팅 /led/&lt;state&gt; 로 LED |
| **핀** | LED 4 |
| **URL** | /led/on  /led/off  (/led/&lt;state&gt;) |
| **키워드** | 동적 라우팅 꺾쇠 URL 변수 &lt;state&gt; LED |
| **실행** | ~/final/py 03_led_dynamic.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 동적 라우팅 /led/<state> 로 LED
# 핀:   LED 4
# URL:  /led/on  /led/off  (/led/<state>)
# 키워드: 동적 라우팅 꺾쇠 URL 변수 <state> LED
# 실행: ~/final/py 03_led_dynamic.py   (종료 Ctrl+C)
# (정리 파일의 ex_led_bracket 에서 자동 생성)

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

app.run(host="0.0.0.0")
````

### 04_led_query.py {#f-01-flask-basic-04-led-query-py}

`~/final/01_flask_basic/04_led_query.py`

| 항목 | 내용 |
|---|---|
| **기능** | 쿼리스트링 ?state=on/off 로 LED + 없거나 틀리면 에러 문자열 |
| **핀** | LED 4 |
| **URL** | /led?state=on  /led?state=off  /led  /led?state=abc |
| **키워드** | 쿼리스트링 request.args.get 기본값 에러 처리 물음표 파라미터 |
| **실행** | ~/final/py 04_led_query.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 쿼리스트링 ?state=on/off 로 LED + 없거나 틀리면 에러 문자열
# 핀:   LED 4
# URL:  /led?state=on  /led?state=off  /led  /led?state=abc
# 키워드: 쿼리스트링 request.args.get 기본값 에러 처리 물음표 파라미터
# 실행: ~/final/py 04_led_query.py   (종료 Ctrl+C)
# (정리 파일의 ex_led_query_error 에서 자동 생성)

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
    state = request.args.get("state", "error")   # state 가 없으면 "error"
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

app.run(host="0.0.0.0")
````

### 05_query_two.py {#f-01-flask-basic-05-query-two-py}

`~/final/01_flask_basic/05_query_two.py`

| 항목 | 내용 |
|---|---|
| **기능** | 쿼리스트링 2개 ?pin=&state= 로 LED 여러 개 중 하나 제어 |
| **핀** | LED 23 24 25 |
| **URL** | /led?pin=23&state=on |
| **키워드** | 쿼리스트링 2개 파라미터 여러 LED 핀 선택 int 변환 Wrong pin |
| **실행** | ~/final/py 05_query_two.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 쿼리스트링 2개 ?pin=&state= 로 LED 여러 개 중 하나 제어
# 핀:   LED 23 24 25
# URL:  /led?pin=23&state=on
# 키워드: 쿼리스트링 2개 파라미터 여러 LED 핀 선택 int 변환 Wrong pin
# 실행: ~/final/py 05_query_two.py   (종료 Ctrl+C)
# (정리 파일의 ex_v1_query_two 에서 자동 생성)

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
````

## 02_flask_html — Flask + HTML: templates/static, fetch 버튼, Jinja for {#f-02-flask-html}

### 01_index_fetch.py {#f-02-flask-html-01-index-fetch-py}

`~/final/02_flask_html/01_index_fetch.py`

| 항목 | 내용 |
|---|---|
| **기능** | HTML 버튼 2개 → fetch('/led/on') → 결과를 #result 에 표시 |
| **핀** | LED 4 |
| **URL** | /  /led/on  /led/off |
| **키워드** | HTML 버튼 fetch render_template templates static css 웹페이지 index.html 자바스크립트 |
| **실행** | ~/final/py 01_index_fetch.py   (종료 Ctrl+C)   템플릿: index.html, style.css |

````python
#-*-coding:utf-8-*-
# 기능: HTML 버튼 2개 → fetch('/led/on') → 결과를 #result 에 표시
# 핀:   LED 4
# URL:  /  /led/on  /led/off
# 키워드: HTML 버튼 fetch render_template templates static css 웹페이지 index.html 자바스크립트
# 실행: ~/final/py 01_index_fetch.py   (종료 Ctrl+C)   템플릿: index.html, style.css
# (정리 파일의 ex_index_fetch 에서 자동 생성)

from flask import Flask, request
from flask import render_template
import RPi.GPIO as GPIO

LED = 4
app = Flask(__name__)
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def home():
    return render_template("index.html")

@app.route("/led/on")
def led_on():
    try:
        GPIO.output(LED, GPIO.HIGH)
        return "ok"
    except Exception:                 # 강의: except expression as identifier:
        return "fail"

@app.route("/led/off")
def led_off():
    try:
        GPIO.output(LED, GPIO.LOW)
        return "ok"
    except Exception:
        return "fail"

app.run(host="0.0.0.0")
````

### 02_homeLED.py {#f-02-flask-html-02-homeled-py}

`~/final/02_flask_html/02_homeLED.py`

| 항목 | 내용 |
|---|---|
| **기능** | LED 3개를 딕셔너리로 관리 + Jinja2 for 문으로 표 + 링크로 on/off |
| **핀** | LED 23(빨강) 24(노랑) 25(초록) |
| **URL** | /  /&lt;changePin&gt;/&lt;action&gt;  예) /23/on |
| **키워드** | homeLED 딕셔너리 pins Jinja2 템플릿 변수 for if LED 3개 상태 표시 |
| **실행** | ~/final/py 02_homeLED.py   (종료 Ctrl+C)   템플릿: homeLED.html |

````python
#-*-coding:utf-8-*-
# 기능: LED 3개를 딕셔너리로 관리 + Jinja2 for 문으로 표 + 링크로 on/off
# 핀:   LED 23(빨강) 24(노랑) 25(초록)
# URL:  /  /<changePin>/<action>  예) /23/on
# 키워드: homeLED 딕셔너리 pins Jinja2 템플릿 변수 for if LED 3개 상태 표시
# 실행: ~/final/py 02_homeLED.py   (종료 Ctrl+C)   템플릿: homeLED.html
# (정리 파일의 ex_homeled 에서 자동 생성)

import RPi.GPIO as GPIO
from flask import Flask, render_template, request

app = Flask(__name__)

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

pins = {
    23: {'name': 'RED LED', 'state': GPIO.LOW},
    24: {'name': 'Yellow LED', 'state': GPIO.LOW},
    25: {'name': 'Green LED', 'state': GPIO.LOW}
}

for pin in pins:
    GPIO.setup(pin, GPIO.OUT)
    GPIO.output(pin, GPIO.LOW)

@app.route("/")
def main():
    for pin in pins:
        pins[pin]['state'] = GPIO.input(pin)
    templateData = {'pins': pins}
    return render_template('homeLED.html', **templateData)

@app.route("/<changePin>/<action>")
def action(changePin, action):
    changePin = int(changePin)
    deviceName = pins[changePin]['name']
    if action == 'on':
        GPIO.output(changePin, GPIO.HIGH)
    if action == 'off':
        GPIO.output(changePin, GPIO.LOW)
    pins[changePin]['state'] = GPIO.input(changePin)
    templateData = {'pins': pins}
    return render_template('homeLED.html', **templateData)

app.run(host="0.0.0.0", port=5000, debug=False)
````

#### 02_flask_html 의 templates / static

Flask 파일과 **같은 폴더**에 두어야 `render_template` 이 찾습니다 (`cp -r templates static 답안폴더/`).

**`02_flask_html/static/style.css`**

````css
body {
    background-color: antiquewhite;
}
.container {                 /* 위아래 0, 좌우 auto → 가운데 정렬 */
    width: 700px;
    margin: 0 auto;
    text-align: center;
}
.main {                      /* 자식 div 들을 가로로 나란히 */
    display: flex;
}
.main div {                  /* 자식들이 공간을 1:1 로 나눔 */
    flex: 1;
}
.main div button {
    background-color: rgb(192, 114, 114);
    width: 150px;
    height: 80px;
    border-radius: 10px;
}
````

**`02_flask_html/templates/homeLED.html`**

````html
<!DOCTYPE html>
<html lang='ko'>
<head>
    <meta charset="UTF-8">
    <title>GPIO TEST</title>
    <style>
        body {font-size:120%;}
        #main {display: table; margin: auto; padding: 0 10px 0 10px;}
        .button {padding: 5px 5px 5px 5px; width: 100%; font-size: 120%;}
        #but1 {background-color: mistyrose;}
        #but2 {background-color: honeydew;}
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
````

**`02_flask_html/templates/index.html`**

````html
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
            <h2>HOME IoT</h2>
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
````

## 03_flask_sensor — Flask + 센서: 버튼, PWM, 초음파, ADC, 대시보드, 토글, OLED {#f-03-flask-sensor}

### 01_button_web.py {#f-03-flask-sensor-01-button-web-py}

`~/final/03_flask_sensor/01_button_web.py`

| 항목 | 내용 |
|---|---|
| **기능** | 버튼 상태를 웹으로 확인 (누름/안 누름) |
| **핀** | 버튼 15 (pull-down) |
| **URL** | /button |
| **키워드** | 버튼 상태 웹 GPIO.input pressed released 스위치 |
| **실행** | ~/final/py 01_button_web.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 버튼 상태를 웹으로 확인 (누름/안 누름)
# 핀:   버튼 15 (pull-down)
# URL:  /button
# 키워드: 버튼 상태 웹 GPIO.input pressed released 스위치
# 실행: ~/final/py 01_button_web.py   (종료 Ctrl+C)
# (정리 파일의 ex_v2_button 에서 자동 생성)

from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)
button_pin = 15
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

@app.route("/button")
def button():
    if GPIO.input(button_pin) == GPIO.HIGH:
        return "Button pressed"
    else:
        return "Button released"

try:
    app.run(host="0.0.0.0")
finally:
    GPIO.cleanup()
````

### 02_pwm_web.py {#f-03-flask-sensor-02-pwm-web-py}

`~/final/03_flask_sensor/02_pwm_web.py`

| 항목 | 내용 |
|---|---|
| **기능** | URL 로 PWM 듀티비 바꾸기 → LED 밝기 |
| **핀** | LED 18 (PWM 50Hz) |
| **URL** | /bright/&lt;duty&gt;  예) /bright/30 |
| **키워드** | PWM 밝기 듀티비 ChangeDutyCycle URL 숫자 int 0~100 |
| **실행** | ~/final/py 02_pwm_web.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: URL 로 PWM 듀티비 바꾸기 → LED 밝기
# 핀:   LED 18 (PWM 50Hz)
# URL:  /bright/<duty>  예) /bright/30
# 키워드: PWM 밝기 듀티비 ChangeDutyCycle URL 숫자 int 0~100
# 실행: ~/final/py 02_pwm_web.py   (종료 Ctrl+C)
# (정리 파일의 ex_v3_pwm 에서 자동 생성)

from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)
led_pin = 18
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(led_pin, GPIO.OUT)
p = GPIO.PWM(led_pin, 50)
p.start(0)

@app.route("/bright/<duty>")
def bright(duty):
    duty = int(duty)
    if duty < 0 or duty > 100:
        return "duty must be 0~100"
    p.ChangeDutyCycle(duty)
    return "Duty cycle = %d" % duty

try:
    app.run(host="0.0.0.0")
finally:
    p.stop()
    GPIO.cleanup()
````

### 03_distance_web.py {#f-03-flask-sensor-03-distance-web-py}

`~/final/03_flask_sensor/03_distance_web.py`

| 항목 | 내용 |
|---|---|
| **기능** | 초음파 거리를 웹으로 반환 (센서 응답 없으면 sensor error) |
| **핀** | TRIG 23  ECHO 24 |
| **URL** | /distance |
| **키워드** | 초음파 HC-SR04 거리 cm 웹 get_distance timeout |
| **실행** | ~/final/py 03_distance_web.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 초음파 거리를 웹으로 반환 (센서 응답 없으면 sensor error)
# 핀:   TRIG 23  ECHO 24
# URL:  /distance
# 키워드: 초음파 HC-SR04 거리 cm 웹 get_distance timeout
# 실행: ~/final/py 03_distance_web.py   (종료 Ctrl+C)
# (정리 파일의 ex_v4_distance 에서 자동 생성)

from flask import Flask
import RPi.GPIO as GPIO
import time

app = Flask(__name__)
TRIG = 23
ECHO = 24
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)
GPIO.output(TRIG, False)
time.sleep(2)

def get_distance():
    GPIO.output(TRIG, True)
    time.sleep(0.00001)
    GPIO.output(TRIG, False)
    start = stop = time.time()
    timeout = time.time() + 0.1                  # 센서가 응답 없으면 웹 요청이 영원히 멈춤 → 0.1초 제한
    while GPIO.input(ECHO) == False and time.time() < timeout:
        start = time.time()
    while GPIO.input(ECHO) == True and time.time() < timeout:
        stop = time.time()
    if time.time() >= timeout:
        return -1
    return (stop - start) * 34000 / 2

@app.route("/distance")
def distance():
    d = get_distance()
    if d < 0:
        return "sensor error"
    return "Distance : %.1f cm" % d

try:
    app.run(host="0.0.0.0")
finally:
    GPIO.cleanup()
````

### 04_adc_web.py {#f-03-flask-sensor-04-adc-web-py}

`~/final/03_flask_sensor/04_adc_web.py`

| 항목 | 내용 |
|---|---|
| **기능** | MCP3008 채널 값을 웹으로 (가변저항/LDR/조이스틱 아무거나) |
| **핀** | MCP3008 SPI CE0 |
| **URL** | /adc/&lt;ch&gt;  예) /adc/0 |
| **키워드** | MCP3008 ADC readadc spidev 가변저항 아날로그 전압 채널 웹 |
| **실행** | ~/final/py 04_adc_web.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: MCP3008 채널 값을 웹으로 (가변저항/LDR/조이스틱 아무거나)
# 핀:   MCP3008 SPI CE0
# URL:  /adc/<ch>  예) /adc/0
# 키워드: MCP3008 ADC readadc spidev 가변저항 아날로그 전압 채널 웹
# 실행: ~/final/py 04_adc_web.py   (종료 Ctrl+C)
# (정리 파일의 ex_v5_adc 에서 자동 생성)

from flask import Flask
import spidev

app = Flask(__name__)
spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

@app.route("/adc/<ch>")
def adc(ch):
    value = readadc(int(ch))
    if value == -1:
        return "channel must be 0~7"
    return "CH{} Value: {} ({:.2f} V)".format(ch, value, value * 3.3 / 1023)

app.run(host="0.0.0.0")
````

### 05_sensor_dashboard.py {#f-03-flask-sensor-05-sensor-dashboard-py}

`~/final/03_flask_sensor/05_sensor_dashboard.py`

| 항목 | 내용 |
|---|---|
| **기능** | 센서 대시보드: 버튼 4개(거리/조도/LED on/off) → fetch → #result |
| **핀** | TRIG 23  ECHO 24  LED 20  LDR=MCP3008 CH0 |
| **URL** | /  /distance  /ldr  /led/on  /led/off |
| **키워드** | 대시보드 초음파 조도 LDR 어두움 밝음 Dark Bright 500 LED fetch 버튼 여러 개 중간+기말 조합 |
| **실행** | ~/final/py 05_sensor_dashboard.py   (종료 Ctrl+C)   템플릿: sensor.html, style.css |

````python
#-*-coding:utf-8-*-
# 기능: 센서 대시보드: 버튼 4개(거리/조도/LED on/off) → fetch → #result
# 핀:   TRIG 23  ECHO 24  LED 20  LDR=MCP3008 CH0
# URL:  /  /distance  /ldr  /led/on  /led/off
# 키워드: 대시보드 초음파 조도 LDR 어두움 밝음 Dark Bright 500 LED fetch 버튼 여러 개 중간+기말 조합
# 실행: ~/final/py 05_sensor_dashboard.py   (종료 Ctrl+C)   템플릿: sensor.html, style.css
# (정리 파일의 ex_v8_sensor_dashboard 에서 자동 생성)

from flask import Flask, render_template
import RPi.GPIO as GPIO
import spidev
import time

app = Flask(__name__)

TRIG = 23
ECHO = 24
LED = 20
ldr_channel = 0

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)
GPIO.output(TRIG, False)

spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    return ((r[1] & 3) << 8) + r[2]

def get_distance():
    GPIO.output(TRIG, True)
    time.sleep(0.00001)
    GPIO.output(TRIG, False)
    start = stop = time.time()                   # 루프가 안 돌 때 NameError 방지
    timeout = time.time() + 0.1                  # 센서 미연결 시 웹이 멈추지 않게
    while GPIO.input(ECHO) == False and time.time() < timeout:
        start = time.time()
    while GPIO.input(ECHO) == True and time.time() < timeout:
        stop = time.time()
    if time.time() >= timeout:                   # 시간 초과 = 센서 응답 없음
        return -1
    return (stop - start) * 34300 / 2

@app.route("/")
def home():
    return render_template("sensor.html")

@app.route("/distance")
def distance():
    d = get_distance()
    if d < 0:
        return "sensor error"
    if d < 10:
        return "Distance : %.1f cm (Too close!)" % d
    return "Distance : %.1f cm" % d

@app.route("/ldr")
def ldr():
    value = readadc(ldr_channel)
    state = "Dark" if value >= 500 else "Bright"   # 중간고사 기준값 500 (회로에 따라 반대일 수 있음)
    return "LDR Value: %d (%s)" % (value, state)

@app.route("/led/<state>")
def led(state):
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    elif state == "off":
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"
    return "error"

try:
    app.run(host="0.0.0.0")
finally:
    spi.close()
    GPIO.cleanup()
````

### 06_button_toggle_web.py {#f-03-flask-sensor-06-button-toggle-web-py}

`~/final/03_flask_sensor/06_button_toggle_web.py`

| 항목 | 내용 |
|---|---|
| **기능** | 버튼 누를 때마다 LED 토글(callback + global) + 웹에서 상태 확인/변경 (중간2 버튼 토글 + Flask 조합) |
| **핀** | 버튼 15 (pull-down)  LED 20 |
| **URL** | /state  /led/on  /led/off  /count |
| **키워드** | 버튼 콜백 토글 global 웹 상태 LED add_event_detect 누른 횟수 count 조합 |
| **실행** | ~/final/py 06_button_toggle_web.py   (종료 Ctrl+C) |
| **메모** | callback 은 백그라운드 스레드에서 돌고 app.run 은 메인에서 멈춰 있음 → 둘이 동시에 동작 |

````python
#-*-coding:utf-8-*-
# 기능: 버튼 누를 때마다 LED 토글(callback + global) + 웹에서 상태 확인/변경 (중간2 버튼 토글 + Flask 조합)
# 핀:   버튼 15 (pull-down)  LED 20
# URL:  /state  /led/on  /led/off  /count
# 키워드: 버튼 콜백 토글 global 웹 상태 LED add_event_detect 누른 횟수 count 조합
# 실행: ~/final/py 06_button_toggle_web.py   (종료 Ctrl+C)
# 메모: callback 은 백그라운드 스레드에서 돌고 app.run 은 메인에서 멈춰 있음 → 둘이 동시에 동작

from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)

button_pin = 15
LED = 20

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

light_on = False        # 현재 LED 상태
count = 0               # 버튼 누른 횟수


def button_callback(channel):
    global light_on, count              # 바깥 변수를 바꾸려면 global 필수
    light_on = not light_on             # False <=> True
    count = count + 1
    GPIO.output(LED, light_on)          # True → 켜짐, False → 꺼짐
    print("button pushed:", count, "LED", "ON" if light_on else "OFF")


GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)


@app.route("/state")
def state():
    if light_on:
        return "LED is ON"
    return "LED is OFF"


@app.route("/led/<action>")
def led(action):
    global light_on
    if action == "on":
        light_on = True
    elif action == "off":
        light_on = False
    else:
        return "error"
    GPIO.output(LED, light_on)
    return "LED " + action.upper()


@app.route("/count")
def get_count():
    return "Button pushed %d times" % count


if __name__ == "__main__":
    try:
        app.run(host="0.0.0.0")
    finally:
        GPIO.cleanup()
````

### 07_oled_web.py {#f-03-flask-sensor-07-oled-web-py}

`~/final/03_flask_sensor/07_oled_web.py`

| 항목 | 내용 |
|---|---|
| **기능** | 웹으로 보낸 글자를 OLED 에 표시 + 센서 값을 1초마다 OLED 에 갱신하는 스레드 (OLED + Flask 조합) |
| **핀** | OLED I2C (SDA=GPIO2, SCL=GPIO3, 0x3C)  LDR=MCP3008 CH0 |
| **URL** | /oled/&lt;msg&gt;  /oled?msg=hello  /ldr |
| **키워드** | OLED 웹 메시지 표시 flask 스레드 threading 동시 실행 센서 갱신 LDR 조합 쿼리스트링 |
| **실행** | ~/final/py 07_oled_web.py   (종료 Ctrl+C) |
| **메모** | while True 루프와 app.run 을 같이 쓰려면 루프를 threading.Thread(daemon=True) 로 돌린다 |

````python
#-*-coding:utf-8-*-
# 기능: 웹으로 보낸 글자를 OLED 에 표시 + 센서 값을 1초마다 OLED 에 갱신하는 스레드 (OLED + Flask 조합)
# 핀:   OLED I2C (SDA=GPIO2, SCL=GPIO3, 0x3C)  LDR=MCP3008 CH0
# URL:  /oled/<msg>  /oled?msg=hello  /ldr
# 키워드: OLED 웹 메시지 표시 flask 스레드 threading 동시 실행 센서 갱신 LDR 조합 쿼리스트링
# 실행: ~/final/py 07_oled_web.py   (종료 Ctrl+C)
# 메모: while True 루프와 app.run 을 같이 쓰려면 루프를 threading.Thread(daemon=True) 로 돌린다

import time
import threading
from flask import Flask, request
import spidev
import adafruit_ssd1306
import busio
from board import SCL, SDA
from PIL import Image, ImageDraw, ImageFont

app = Flask(__name__)

# ---- MCP3008 ----
spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000


def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    return ((r[1] & 3) << 8) + r[2]


# ---- OLED ----
i2c = busio.I2C(SCL, SDA)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
display.fill(0)
display.show()
width = display.width
height = display.height
image = Image.new('1', (width, height))
draw = ImageDraw.Draw(image)
font = ImageFont.load_default()
lock = threading.Lock()          # 웹 요청과 스레드가 동시에 OLED 를 그리지 않게


def oled_show(*lines):
    with lock:
        draw.rectangle((0, 0, width, height), outline=0, fill=0)
        y = -2
        for line in lines:
            draw.text((0, y), str(line), font=font, fill=255)
            y += 8
        display.image(image)
        display.show()


message = "Hello"                # 웹에서 바꾸는 글자


def sensor_loop():               # 1초마다 OLED 갱신 (백그라운드)
    while True:
        value = readadc(0)
        oled_show("MSG: " + message, "LDR: %d" % value, time.strftime("%H:%M:%S"))
        time.sleep(1)


@app.route("/oled/<msg>")
def oled_path(msg):
    global message
    message = msg
    return "OLED <- " + msg


@app.route("/oled")
def oled_query():
    global message
    message = request.args.get("msg", "no message")
    return "OLED <- " + message


@app.route("/ldr")
def ldr():
    return "LDR Value: %d" % readadc(0)


if __name__ == "__main__":
    threading.Thread(target=sensor_loop, daemon=True).start()   # 루프는 스레드로
    try:
        app.run(host="0.0.0.0")                                   # Flask 는 메인에서
    finally:
        display.fill(0)
        display.show()
        spi.close()
````

#### 03_flask_sensor 의 templates / static

Flask 파일과 **같은 폴더**에 두어야 `render_template` 이 찾습니다 (`cp -r templates static 답안폴더/`).

**`03_flask_sensor/static/style.css`**

````css
body {
    background-color: antiquewhite;
}
.container {                 /* 위아래 0, 좌우 auto → 가운데 정렬 */
    width: 700px;
    margin: 0 auto;
    text-align: center;
}
.main {                      /* 자식 div 들을 가로로 나란히 */
    display: flex;
}
.main div {                  /* 자식들이 공간을 1:1 로 나눔 */
    flex: 1;
}
.main div button {
    background-color: rgb(192, 114, 114);
    width: 150px;
    height: 80px;
    border-radius: 10px;
}
````

**`03_flask_sensor/templates/sensor.html`**

````html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>SENSOR</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>HOME SENSOR</h2>
        </div>
        <div class="main">
            <div><button onclick="get_data('/distance')">Distance</button></div>
            <div><button onclick="get_data('/ldr')">Light</button></div>
            <div><button onclick="get_data('/led/on')">LED ON</button></div>
            <div><button onclick="get_data('/led/off')">LED OFF</button></div>
        </div>
        <div id="result">
        </div>
    </div>
    <script>
        function get_data(path) {
            fetch(path)
                .then(response => response.text())
                .then(data => {
                    document.querySelector("#result").innerHTML = "<h1>" + data + "</h1>";
                });
        }
    </script>
</body>
</html>
````

## 04_mqtt — MQTT: paho pub/sub, Flask ↔ NodeMCU, 버튼 ↔ LED {#f-04-mqtt}

### 01_flask_mqtt.py {#f-04-mqtt-01-flask-mqtt-py}

`~/final/04_mqtt/01_flask_mqtt.py`

| 항목 | 내용 |
|---|---|
| **기능** | 웹에서 /LED/on → inTopic 에 '1' publish → NodeMCU LED ON (강의 py_mqtt_client.py) |
| **핀** | - (NodeMCU 쪽은 07_arduino/02_mqtt_esp8266) |
| **URL** | /  /LED/on  /LED/off |
| **키워드** | MQTT paho publish inTopic flask NodeMCU LED 웹 broker localhost 1883 loop_start |
| **실행** | ~/final/py 01_flask_mqtt.py   (종료 Ctrl+C)   템플릿: main.html |
| **메모** | 확인: 다른 터미널에서 mosquitto_sub -d -t inTopic |

````python
#-*-coding:utf-8-*-
# 기능: 웹에서 /LED/on → inTopic 에 '1' publish → NodeMCU LED ON (강의 py_mqtt_client.py)
# 핀:   - (NodeMCU 쪽은 07_arduino/02_mqtt_esp8266)
# URL:  /  /LED/on  /LED/off
# 키워드: MQTT paho publish inTopic flask NodeMCU LED 웹 broker localhost 1883 loop_start
# 실행: ~/final/py 01_flask_mqtt.py   (종료 Ctrl+C)   템플릿: main.html
# 메모: 확인: 다른 터미널에서 mosquitto_sub -d -t inTopic
# (정리 파일의 ex_flask_mqtt 에서 자동 생성)

import paho.mqtt.client as mqtt
from flask import Flask, render_template, request

mqttc = mqtt.Client()                     # 2.x 에서 에러나면 mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)
app = Flask(__name__)
message = 'NodeMCU LED on'
led = {'name': 'NodeMCU LED pin', 'state': 'ON'}

@app.route('/')
def main():
    mqttc.publish('inTopic', '1')         # inTopic 에 "1" 게시 → NodeMCU LED ON
    templateData = {'message': message, 'led': led}
    return render_template('main.html', **templateData)

@app.route('/LED/<action>')
def action(action):
    if action == 'on':
        mqttc.publish('inTopic', '1')
        led['state'] = 'ON'
        message = 'NodeMCU LED on'
    if action == 'off':
        mqttc.publish('inTopic', '0')     # inTopic 에 "0" 게시 → NodeMCU LED OFF
        led['state'] = 'OFF'
        message = 'NodeMCU LED off'
    templateData = {'message': message, 'led': led}   # on/off 외 값이면 message 미정의 에러 (강의 코드 그대로)
    return render_template('main.html', **templateData)

mqttc.connect('localhost', 1883, 60)      # broker 연결 (IP, 포트, keepalive)
mqttc.loop_start()                        # MQTT client 실행 (background)
app.run(host='0.0.0.0', debug=False)      # Flask 실행 (여기서 멈춰 있음 → 맨 마지막)
````

### 02_mqtt_sub.py {#f-04-mqtt-02-mqtt-sub-py}

`~/final/04_mqtt/02_mqtt_sub.py`

| 항목 | 내용 |
|---|---|
| **기능** | outTopic 구독해서 받은 메시지 출력 (= mosquitto_sub -t outTopic) |
| **키워드** | MQTT subscribe 구독 on_message on_connect payload decode loop_forever outTopic |
| **실행** | ~/final/py 02_mqtt_sub.py   (종료 Ctrl+C) |
| **메모** | 확인: mosquitto_pub -t outTopic -m hi |

````python
#-*-coding:utf-8-*-
# 기능: outTopic 구독해서 받은 메시지 출력 (= mosquitto_sub -t outTopic)
# 핀:   -
# URL:  -
# 키워드: MQTT subscribe 구독 on_message on_connect payload decode loop_forever outTopic
# 실행: ~/final/py 02_mqtt_sub.py   (종료 Ctrl+C)
# 메모: 확인: mosquitto_pub -t outTopic -m hi
# (정리 파일의 ex_mqtt_subscribe 에서 자동 생성)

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
````

### 03_mqtt_pub.py {#f-04-mqtt-03-mqtt-pub-py}

`~/final/04_mqtt/03_mqtt_pub.py`

| 항목 | 내용 |
|---|---|
| **기능** | 토픽에 메시지 한 번 publish 하고 끝 (= mosquitto_pub -t inTopic -m 1) |
| **키워드** | MQTT publish 게시 한 번 보내기 inTopic paho connect disconnect |
| **실행** | ~/final/py 03_mqtt_pub.py inTopic 1     (인자 없으면 inTopic 에 "1") |
| **메모** | 확인은 다른 터미널에서 mosquitto_sub -d -t inTopic |

````python
#-*-coding:utf-8-*-
# 기능: 토픽에 메시지 한 번 publish 하고 끝 (= mosquitto_pub -t inTopic -m 1)
# 핀:   -
# URL:  -
# 키워드: MQTT publish 게시 한 번 보내기 inTopic paho connect disconnect
# 실행: ~/final/py 03_mqtt_pub.py inTopic 1     (인자 없으면 inTopic 에 "1")
# 메모: 확인은 다른 터미널에서 mosquitto_sub -d -t inTopic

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
````

### 04_button_to_nodemcu.py {#f-04-mqtt-04-button-to-nodemcu-py}

`~/final/04_mqtt/04_button_to_nodemcu.py`

| 항목 | 내용 |
|---|---|
| **기능** | RPi 버튼 누를 때마다 inTopic 에 '1'/'0' 번갈아 publish → NodeMCU LED 토글 |
| **핀** | 버튼 15 (pull-down)   (NodeMCU 쪽: 07_arduino/02_mqtt_esp8266) |
| **키워드** | MQTT 버튼 콜백 publish inTopic NodeMCU LED 토글 global RPi 에서 NodeMCU 제어 |
| **실행** | ~/final/py 04_button_to_nodemcu.py   (종료 Ctrl+C) |
| **메모** | NodeMCU 없이 확인 → 다른 터미널에서 mosquitto_sub -d -t inTopic |

````python
#-*-coding:utf-8-*-
# 기능: RPi 버튼 누를 때마다 inTopic 에 '1'/'0' 번갈아 publish → NodeMCU LED 토글
# 핀:   버튼 15 (pull-down)   (NodeMCU 쪽: 07_arduino/02_mqtt_esp8266)
# URL:  -
# 키워드: MQTT 버튼 콜백 publish inTopic NodeMCU LED 토글 global RPi 에서 NodeMCU 제어
# 실행: ~/final/py 04_button_to_nodemcu.py   (종료 Ctrl+C)
# 메모: NodeMCU 없이 확인 → 다른 터미널에서 mosquitto_sub -d -t inTopic

import time
import RPi.GPIO as GPIO
import paho.mqtt.client as mqtt

button_pin = 15
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

mqttc = mqtt.Client()
mqttc.connect("localhost", 1883, 60)
mqttc.loop_start()                      # 네트워크 처리는 백그라운드

led_on = False


def button_callback(channel):
    global led_on
    led_on = not led_on
    if led_on:
        mqttc.publish("inTopic", "1")   # NodeMCU LED ON
        print("publish inTopic 1")
    else:
        mqttc.publish("inTopic", "0")   # NodeMCU LED OFF
        print("publish inTopic 0")


GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)

try:
    while True:
        time.sleep(0.1)
except KeyboardInterrupt:
    pass
finally:
    mqttc.loop_stop()
    mqttc.disconnect()
    GPIO.cleanup()
````

### 05_mqtt_sub_web.py {#f-04-mqtt-05-mqtt-sub-web-py}

`~/final/04_mqtt/05_mqtt_sub_web.py`

| 항목 | 내용 |
|---|---|
| **기능** | NodeMCU 가 sensor 토픽에 보내는 값을 구독해서 저장 → 웹 /value 로 최신 값 표시 + /led/&lt;on\|off&gt; 로 inTopic publish |
| **핀** | -   (NodeMCU 쪽: 07_arduino/05_mqtt_a0_publish, 02_mqtt_esp8266) |
| **URL** | /value  /led/on  /led/off |
| **키워드** | MQTT subscribe 구독 웹 flask 최신 값 센서 sensor 토픽 on_message global publish 조합 NodeMCU A0 |
| **실행** | ~/final/py 05_mqtt_sub_web.py   (종료 Ctrl+C) |
| **메모** | NodeMCU 없이 확인 → mosquitto_pub -t sensor -m 512  →  curl localhost:5000/value |

````python
#-*-coding:utf-8-*-
# 기능: NodeMCU 가 sensor 토픽에 보내는 값을 구독해서 저장 → 웹 /value 로 최신 값 표시 + /led/<on|off> 로 inTopic publish
# 핀:   -   (NodeMCU 쪽: 07_arduino/05_mqtt_a0_publish, 02_mqtt_esp8266)
# URL:  /value  /led/on  /led/off
# 키워드: MQTT subscribe 구독 웹 flask 최신 값 센서 sensor 토픽 on_message global publish 조합 NodeMCU A0
# 실행: ~/final/py 05_mqtt_sub_web.py   (종료 Ctrl+C)
# 메모: NodeMCU 없이 확인 → mosquitto_pub -t sensor -m 512  →  curl localhost:5000/value

from flask import Flask
import paho.mqtt.client as mqtt

app = Flask(__name__)
latest = "no data"            # 마지막으로 받은 메시지


def on_connect(client, userdata, flags, rc):
    print("connected, rc =", rc)
    client.subscribe("sensor")          # 연결되면 구독 (재접속 때도 다시 구독됨)


def on_message(client, userdata, msg):
    global latest
    latest = msg.payload.decode()       # bytes → 문자열
    print(msg.topic, latest)


mqttc = mqtt.Client()
mqttc.on_connect = on_connect           # 괄호 없이 함수 이름만
mqttc.on_message = on_message


@app.route("/value")
def value():
    return "Sensor value: " + latest


@app.route("/led/<action>")
def led(action):
    if action == "on":
        mqttc.publish("inTopic", "1")
    elif action == "off":
        mqttc.publish("inTopic", "0")
    else:
        return "error"
    return "NodeMCU LED " + action


if __name__ == "__main__":
    mqttc.connect("localhost", 1883, 60)
    mqttc.loop_start()                  # 구독 처리는 백그라운드 (loop_forever 쓰면 Flask 가 안 돎)
    app.run(host="0.0.0.0")
````

### 06_mqtt_sub_led.py {#f-04-mqtt-06-mqtt-sub-led-py}

`~/final/04_mqtt/06_mqtt_sub_led.py`

| 항목 | 내용 |
|---|---|
| **기능** | button 토픽 구독 → 메시지 오면 RPi LED 토글 ("on"/"off" 오면 그대로) |
| **핀** | LED 20   (NodeMCU 쪽: 07_arduino/06_mqtt_button_publish) |
| **키워드** | MQTT subscribe 구독 RPi LED 제어 NodeMCU 버튼 on_message 토글 loop_forever |
| **실행** | ~/final/py 06_mqtt_sub_led.py   (종료 Ctrl+C) |
| **메모** | NodeMCU 없이 확인 → mosquitto_pub -t button -m pressed  (또는 -m on / -m off) |

````python
#-*-coding:utf-8-*-
# 기능: button 토픽 구독 → 메시지 오면 RPi LED 토글 ("on"/"off" 오면 그대로)
# 핀:   LED 20   (NodeMCU 쪽: 07_arduino/06_mqtt_button_publish)
# URL:  -
# 키워드: MQTT subscribe 구독 RPi LED 제어 NodeMCU 버튼 on_message 토글 loop_forever
# 실행: ~/final/py 06_mqtt_sub_led.py   (종료 Ctrl+C)
# 메모: NodeMCU 없이 확인 → mosquitto_pub -t button -m pressed  (또는 -m on / -m off)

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
````

#### 04_mqtt 의 templates / static

Flask 파일과 **같은 폴더**에 두어야 `render_template` 이 찾습니다 (`cp -r templates static 답안폴더/`).

**`04_mqtt/templates/main.html`**

````html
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
````

## 05_api — 기상청 초단기실황 API (T1H / WSD / REH) {#f-05-api}

### 01_today_forecast.py {#f-05-api-01-today-forecast-py}

`~/final/05_api/01_today_forecast.py`

| 항목 | 내용 |
|---|---|
| **기능** | 기상청 초단기실황 API → 기온(T1H) 출력 (강의 today_forecast.py) |
| **키워드** | 날씨 공공데이터 API requests json 기온 T1H 초단기실황 인증키 serviceKey |
| **실행** | ~/final/py 01_today_forecast.py   (종료 Ctrl+C) |
| **메모** | base_date 가 고정값 → 오늘 날짜로 바꿔야 결과 나옴 (02_base_time.py 참고) |

````python
#-*-coding:utf-8-*-
# 기능: 기상청 초단기실황 API → 기온(T1H) 출력 (강의 today_forecast.py)
# 핀:   -
# URL:  -
# 키워드: 날씨 공공데이터 API requests json 기온 T1H 초단기실황 인증키 serviceKey
# 실행: ~/final/py 01_today_forecast.py   (종료 Ctrl+C)
# 메모: base_date 가 고정값 → 오늘 날짜로 바꿔야 결과 나옴 (02_base_time.py 참고)
# (정리 파일의 ex_forecast 에서 자동 생성)

import requests
import json
from urllib.parse import unquote
from pprint import pprint

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'

# 공공데이터포털에서 받은 일반 인증키(Encoding). 강의자료 p60 에 교수님 키 예시 있음
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'   # 일반 인증키(Encoding) — Pi 에선 _put_key.sh 가 채워 둠
decoded_key = unquote(encoded_key)                        # 일반 인증키(Decoding)

params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000', 'dataType': 'JSON',
          'base_date': '20261116', 'base_time': '0600', 'nx': '63', 'ny': '110'}

response = requests.get(url, params=params)               # GET 방식으로 요청

if 200 <= response.status_code < 300:                     # 강의: (>= 200) or (< 300)  → and 가 맞음
    r_dict = json.loads(response.text)                    # JSON 문자열 → 딕셔너리
    pprint(r_dict)

    r_resultcode = r_dict["response"]["header"]['resultCode']
    r_item = r_dict["response"]["body"]["items"]["item"]

    if r_resultcode == '00':
        for item in r_item:
            if (item.get("category") == "T1H"):           # 기온
                result = item
                break

        print(result)
        print("===================================================")
        print("Forecast date (YYMMDD): " + result['baseDate'])
        print("Forecast time (hhmm): " + result['baseTime'])
        print("Temperature (C): " + str(result['obsrValue']))
        print("===================================================")
````

### 02_base_time.py {#f-05-api-02-base-time-py}

`~/final/05_api/02_base_time.py`

| 항목 | 내용 |
|---|---|
| **기능** | 오늘 날짜/시각으로 base_date, base_time 만들기 |
| **키워드** | base_date base_time 오늘 날짜 datetime now strftime timedelta 40분 |
| **실행** | ~/final/py 02_base_time.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 오늘 날짜/시각으로 base_date, base_time 만들기
# 핀:   -
# URL:  -
# 키워드: base_date base_time 오늘 날짜 datetime now strftime timedelta 40분
# 실행: ~/final/py 02_base_time.py   (종료 Ctrl+C)
# (정리 파일의 ex_v6_forecast_today 에서 자동 생성)

from datetime import datetime, timedelta

now = datetime.now()
if now.minute < 40:                        # 초단기실황은 매시 정각 자료가 약 40분 이후 제공
    now = now - timedelta(hours=1)
base_date = now.strftime("%Y%m%d")         # 예) 20261206
base_time = now.strftime("%H00")           # 예) 1400
print("base_date =", base_date, " base_time =", base_time)
````

### 03_weather_buttons.py {#f-05-api-03-weather-buttons-py}

`~/final/05_api/03_weather_buttons.py`

| 항목 | 내용 |
|---|---|
| **기능** | 날씨 버튼 페이지: 기온/풍속/습도 버튼 → fetch → #result (Lec10 퀴즈형, 최신 base_time 자동) |
| **URL** | /  /temp  /wind  /humi |
| **키워드** | 날씨 버튼 기온 풍속 습도 T1H WSD REH fetch 최신 base_time 10분 resultCode 00 퀴즈 |
| **실행** | ~/final/py 03_weather_buttons.py   (종료 Ctrl+C)   템플릿: weather.html, style.css |

````python
#-*-coding:utf-8-*-
# 기능: 날씨 버튼 페이지: 기온/풍속/습도 버튼 → fetch → #result (Lec10 퀴즈형, 최신 base_time 자동)
# 핀:   -
# URL:  /  /temp  /wind  /humi
# 키워드: 날씨 버튼 기온 풍속 습도 T1H WSD REH fetch 최신 base_time 10분 resultCode 00 퀴즈
# 실행: ~/final/py 03_weather_buttons.py   (종료 Ctrl+C)   템플릿: weather.html, style.css
# (정리 파일의 ex_v7_weather_buttons 에서 자동 생성)

from flask import Flask, render_template
import requests
import json
from urllib.parse import unquote
from datetime import datetime, timedelta

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'   # 일반 인증키(Encoding) — Pi 에선 _put_key.sh 가 채워 둠
decoded_key = unquote(encoded_key)

app = Flask(__name__)

def get_latest_items():
    # 자료가 아직 안 올라온 시각이면 resultCode 가 '00' 이 아님 → 10분씩 과거로 가며 재시도
    now = datetime.now()
    for minus in range(0, 60, 10):
        base = now - timedelta(minutes=minus)
        params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000',
                  'dataType': 'JSON', 'base_date': base.strftime("%Y%m%d"),
                  'base_time': base.strftime("%H%M"), 'nx': '63', 'ny': '110'}
        response = requests.get(url, params=params)
        if 200 <= response.status_code < 300:
            r_dict = json.loads(response.text)
            if r_dict['response']['header']['resultCode'] == '00':
                return r_dict["response"]["body"]["items"]["item"]
    return []

def find(category):
    for item in get_latest_items():
        if item.get("category") == category:
            return item
    return None                                  # 못 찾으면 None → 아래에서 "fail"

@app.route("/")
def home():
    return render_template("weather.html")

@app.route("/temp")
def temp():
    r = find("T1H")
    if r is None:
        return "fail"
    return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Temperature (C):{r['obsrValue']}"

@app.route("/wind")
def wind():
    r = find("WSD")
    if r is None:
        return "fail"
    return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Wind Speed (m/s):{r['obsrValue']}"

@app.route("/humi")
def humi():
    r = find("REH")
    if r is None:
        return "fail"
    return f"Date:{r['baseDate']}, Time:{r['baseTime']}, Humidity (%):{r['obsrValue']}"

app.run(host="0.0.0.0")
````

#### 05_api 의 templates / static

Flask 파일과 **같은 폴더**에 두어야 `render_template` 이 찾습니다 (`cp -r templates static 답안폴더/`).

**`05_api/static/style.css`**

````css
body {
    background-color: antiquewhite;
}
.container {                 /* 위아래 0, 좌우 auto → 가운데 정렬 */
    width: 700px;
    margin: 0 auto;
    text-align: center;
}
.main {                      /* 자식 div 들을 가로로 나란히 */
    display: flex;
}
.main div {                  /* 자식들이 공간을 1:1 로 나눔 */
    flex: 1;
}
.main div button {
    background-color: rgb(192, 114, 114);
    width: 150px;
    height: 80px;
    border-radius: 10px;
}
````

**`05_api/templates/weather.html`**

````html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>WEATHER</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Current Weather</h2>
        </div>
        <div class="main">
            <div><button onclick="get_data('/temp')">Get Temperature</button></div>
            <div><button onclick="get_data('/wind')">Get Wind Speed</button></div>
            <div><button onclick="get_data('/humi')">Get Humidity</button></div>
        </div>
        <div id="result">
        </div>
    </div>
    <script>
        // 퀴즈 답안은 버튼마다 함수를 따로 만들었음 (get_temper, get_wind_speed) → 그것도 정답
        function get_data(path) {
            fetch(path)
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
````

## 06_process_cron — 백그라운드 실행, ps/kill, cron / rc.local {#f-06-process-cron}

### 01_process.py {#f-06-process-cron-01-process-py}

`~/final/06_process_cron/01_process.py`

| 항목 | 내용 |
|---|---|
| **기능** | & 로 백그라운드 실행 → ps / netstat / kill 연습용 Flask |
| **핀** | LED 4 |
| **URL** | /led/&lt;state&gt; |
| **키워드** | 프로세스 백그라운드 & ps kill netstat 포트 5000 |
| **실행** | ~/final/py 01_process.py   (종료 Ctrl+C) |
| **메모** | ~/final/py 01_process.py &   →  ps -ef \| grep process  →  kill PID |

````python
#-*-coding:utf-8-*-
# 기능: & 로 백그라운드 실행 → ps / netstat / kill 연습용 Flask
# 핀:   LED 4
# URL:  /led/<state>
# 키워드: 프로세스 백그라운드 & ps kill netstat 포트 5000
# 실행: ~/final/py 01_process.py   (종료 Ctrl+C)
# 메모: ~/final/py 01_process.py &   →  ps -ef | grep process  →  kill PID
# (정리 파일의 ex_process 에서 자동 생성)

from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/led/<state>")
def led(state):
    if (state == "on"):
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    elif (state == "off"):
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"
    else:
        return "error"

app.run(host="0.0.0.0")
````

### 02_cron_led.py {#f-06-process-cron-02-cron-led-py}

`~/final/06_process_cron/02_cron_led.py`

| 항목 | 내용 |
|---|---|
| **기능** | LED 1초 간격 5번 깜빡 후 종료 (cron / rc.local 에 등록하는 그 코드) |
| **핀** | LED 4 |
| **키워드** | cron crontab 부팅 자동 실행 rc.local daemon LED 5번 |
| **실행** | ~/final/py 02_cron_led.py   (종료 Ctrl+C) |
| **메모** | crontab -e → * * * * * /home/semin/final/py /home/semin/final/06_process_cron/02_cron_led.py |

````python
#-*-coding:utf-8-*-
# 기능: LED 1초 간격 5번 깜빡 후 종료 (cron / rc.local 에 등록하는 그 코드)
# 핀:   LED 4
# URL:  -
# 키워드: cron crontab 부팅 자동 실행 rc.local daemon LED 5번
# 실행: ~/final/py 02_cron_led.py   (종료 Ctrl+C)
# 메모: crontab -e → * * * * * /home/semin/final/py /home/semin/final/06_process_cron/02_cron_led.py
# (정리 파일의 ex_cron_led 에서 자동 생성)

import RPi.GPIO as GPIO
import time

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

try:
    num = 0
    while (True):
        time.sleep(1)
        GPIO.output(LED, GPIO.HIGH)
        time.sleep(1)
        GPIO.output(LED, GPIO.LOW)
        num = num + 1
        if (num == 5):
            GPIO.cleanup()
            break
except KeyboardInterrupt:
    GPIO.cleanup()
````

## 07_arduino — NodeMCU(ESP8266) 아두이노 스케치 {#f-07-arduino}

### 01_blink.ino {#f-07-arduino-01-blink-01-blink-ino}

`~/final/07_arduino/01_blink/01_blink.ino`

| 항목 | 내용 |
|---|---|
| **기능** | LED 2초 켜고 1초 끄기 반복 (강의: 예제 &gt; 01.Basics &gt; Blink 수정) |
| **핀** | D0 ─ 220Ω ─ LED(+), LED(-) ─ GND |
| **키워드** | 아두이노 NodeMCU blink LED 깜빡 pinMode digitalWrite delay setup loop |
| **업로드** | Tools &gt; Board &gt; NodeMCU 1.0 (ESP-12E Module), Tools &gt; Port &gt; COM#, → 버튼 |

````arduino
// 기능: LED 2초 켜고 1초 끄기 반복 (강의: 예제 > 01.Basics > Blink 수정)
// 핀:   D0 ─ 220Ω ─ LED(+), LED(-) ─ GND
// 토픽: -
// 키워드: 아두이노 NodeMCU blink LED 깜빡 pinMode digitalWrite delay setup loop
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// (정리 파일의 NODEMCU_* 에서 자동 생성)

int led_pin = D0;                 // NodeMCU 의 디지털 핀 D0 에 LED 연결

void setup() {
  pinMode(led_pin, OUTPUT);       // D0 를 출력으로 설정
}

void loop() {
  digitalWrite(led_pin, HIGH);    // LED 켜기
  delay(2000);                    // 2초 대기 (ms 단위)
  digitalWrite(led_pin, LOW);     // LED 끄기
  delay(1000);                    // 1초 대기
}
````

### 02_mqtt_esp8266.ino {#f-07-arduino-02-mqtt-esp8266-02-mqtt-esp8266-ino}

`~/final/07_arduino/02_mqtt_esp8266/02_mqtt_esp8266.ino`

| 항목 | 내용 |
|---|---|
| **기능** | inTopic 구독('1' → 내장 LED ON, '0' → OFF) + 2초마다 outTopic 에 hello world #N 게시 (강의 예제) |
| **핀** | 내장 LED (BUILTIN_LED, active LOW → LOW 가 켜짐) |
| **토픽** | 구독 inTopic / 게시 outTopic |
| **키워드** | 아두이노 NodeMCU MQTT PubSubClient WiFi ssid password mqtt_server callback publish subscribe |
| **업로드** | Tools &gt; Board &gt; NodeMCU 1.0 (ESP-12E Module), Tools &gt; Port &gt; COM#, → 버튼 |

````arduino
// 기능: inTopic 구독('1' → 내장 LED ON, '0' → OFF) + 2초마다 outTopic 에 hello world #N 게시 (강의 예제)
// 핀:   내장 LED (BUILTIN_LED, active LOW → LOW 가 켜짐)
// 토픽: 구독 inTopic / 게시 outTopic
// 키워드: 아두이노 NodeMCU MQTT PubSubClient WiFi ssid password mqtt_server callback publish subscribe
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// (정리 파일의 NODEMCU_* 에서 자동 생성)

#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";         // WiFi 이름 (2.4GHz 여야 함)
const char* password = "ad123456789!";       // WiFi 암호
const char* mqtt_server = "192.168.137.76";  // MQTT server(broker) = 라즈베리파이 IP

WiFiClient espClient;
PubSubClient client(espClient);
unsigned long lastMsg = 0;
#define MSG_BUFFER_SIZE (50)
char msg[MSG_BUFFER_SIZE];
int value = 0;

void setup_wifi() {                          // WiFi 연결
  delay(10);
  Serial.println();
  Serial.print("Connecting to ");
  Serial.println(ssid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {    // 연결될 때까지 대기
    delay(500);
    Serial.print(".");
  }
  randomSeed(micros());
  Serial.println("");
  Serial.println("WiFi connected");
  Serial.println("IP address: ");
  Serial.println(WiFi.localIP());
}

// 구독 중인 토픽에 메시지가 오면 자동 호출 (파이썬 GPIO callback 과 같은 개념)
void callback(char* topic, byte* payload, unsigned int length) {
  Serial.print("Message arrived [");
  Serial.print(topic);
  Serial.print("] ");
  for (int i = 0; i < length; i++) {
    Serial.print((char)payload[i]);
  }
  Serial.println();
  if ((char)payload[0] == '1') {             // 메시지 첫 글자가 '1' 이면
    digitalWrite(BUILTIN_LED, LOW);          //   LED ON  (active LOW)
  } else {                                   // 그 외 ('0')
    digitalWrite(BUILTIN_LED, HIGH);         //   LED OFF
  }
}

void reconnect() {                           // MQTT server 에 (재)접속
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
      client.publish("outTopic", "hello world");
      client.subscribe("inTopic");           // inTopic 구독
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
  client.setServer(mqtt_server, 1883);       // broker 주소, 포트 1883
  client.setCallback(callback);              // 메시지 수신 시 callback 호출
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();                             // 수신 메시지 처리 (계속 불러줘야 함)

  unsigned long now = millis();              // 부팅 후 경과 ms
  if (now - lastMsg > 2000) {                // 2초마다
    lastMsg = now;
    ++value;
    snprintf(msg, MSG_BUFFER_SIZE, "hello world #%ld", value);
    Serial.print("Publish message: ");
    Serial.println(msg);
    client.publish("outTopic", msg);         // outTopic 에 게시
  }
}
````

### 03_button_led.ino {#f-07-arduino-03-button-led-03-button-led-ino}

`~/final/07_arduino/03_button_led/03_button_led.ino`

| 항목 | 내용 |
|---|---|
| **기능** | 버튼 누를 때마다 LED 토글 (아두이노판 Btn_callbak) — 강의 외 변형 |
| **핀** | 버튼 D1 ─ GND (INPUT_PULLUP: 안 누름 HIGH, 누름 LOW),  LED D0 ─ 220Ω ─ GND |
| **키워드** | 아두이노 NodeMCU 버튼 digitalRead INPUT_PULLUP 토글 LED 이전 상태 비교 엣지 |
| **업로드** | Tools &gt; Board &gt; NodeMCU 1.0 (ESP-12E Module), Tools &gt; Port &gt; COM#, → 버튼 |

````arduino
// 기능: 버튼 누를 때마다 LED 토글 (아두이노판 Btn_callbak) — 강의 외 변형
// 핀:   버튼 D1 ─ GND (INPUT_PULLUP: 안 누름 HIGH, 누름 LOW),  LED D0 ─ 220Ω ─ GND
// 토픽: -
// 키워드: 아두이노 NodeMCU 버튼 digitalRead INPUT_PULLUP 토글 LED 이전 상태 비교 엣지
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼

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
````

### 04_analog_a0.ino {#f-07-arduino-04-analog-a0-04-analog-a0-ino}

`~/final/07_arduino/04_analog_a0/04_analog_a0.ino`

| 항목 | 내용 |
|---|---|
| **기능** | A0 아날로그 값(0~1023) 읽어서 시리얼 출력 + 500 이상이면 LED ON (아두이노판 LDR/가변저항) — 강의 외 변형 |
| **핀** | 센서 출력 → A0 (NodeMCU 는 ADC 내장, MCP3008 필요 없음),  LED D0 |
| **키워드** | 아두이노 NodeMCU analogRead A0 아날로그 LDR 조도 가변저항 시리얼 모니터 Serial.println 500 조건 |
| **업로드** | Tools &gt; Board &gt; NodeMCU 1.0 (ESP-12E Module), Tools &gt; Port &gt; COM#, → 버튼 |

````arduino
// 기능: A0 아날로그 값(0~1023) 읽어서 시리얼 출력 + 500 이상이면 LED ON (아두이노판 LDR/가변저항) — 강의 외 변형
// 핀:   센서 출력 → A0 (NodeMCU 는 ADC 내장, MCP3008 필요 없음),  LED D0
// 토픽: -
// 키워드: 아두이노 NodeMCU analogRead A0 아날로그 LDR 조도 가변저항 시리얼 모니터 Serial.println 500 조건
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼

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
````

### 05_mqtt_a0_publish.ino {#f-07-arduino-05-mqtt-a0-publish-05-mqtt-a0-publish-ino}

`~/final/07_arduino/05_mqtt_a0_publish/05_mqtt_a0_publish.ino`

| 항목 | 내용 |
|---|---|
| **기능** | 2초마다 A0 값을 sensor 토픽에 publish + inTopic 구독('1' ON / '0' OFF) — mqtt_esp8266 변형 |
| **핀** | 센서 → A0,  내장 LED (active LOW) |
| **토픽** | 게시 sensor / 구독 inTopic       (RPi 쪽: 04_mqtt/05_mqtt_sub_web.py  또는 mosquitto_sub -t sensor) |
| **키워드** | 아두이노 NodeMCU MQTT publish analogRead A0 센서 값 보내기 String c_str snprintf 2초 millis |
| **업로드** | Tools &gt; Board &gt; NodeMCU 1.0 (ESP-12E Module), Tools &gt; Port &gt; COM#, → 버튼 |

````arduino
// 기능: 2초마다 A0 값을 sensor 토픽에 publish + inTopic 구독('1' ON / '0' OFF) — mqtt_esp8266 변형
// 핀:   센서 → A0,  내장 LED (active LOW)
// 토픽: 게시 sensor / 구독 inTopic       (RPi 쪽: 04_mqtt/05_mqtt_sub_web.py  또는 mosquitto_sub -t sensor)
// 키워드: 아두이노 NodeMCU MQTT publish analogRead A0 센서 값 보내기 String c_str snprintf 2초 millis
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// 바꿀 곳: ssid, password, mqtt_server (RPi IP: hostname -I)

#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";
const char* password = "ad123456789!";
const char* mqtt_server = "192.168.137.76";

WiFiClient espClient;
PubSubClient client(espClient);
unsigned long lastMsg = 0;
char msg[50];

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
  Serial.print("WiFi connected, IP: ");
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
  if ((char)payload[0] == '1') {
    digitalWrite(BUILTIN_LED, LOW);    // ON (active LOW)
  } else {
    digitalWrite(BUILTIN_LED, HIGH);   // OFF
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
  if (now - lastMsg > 2000) {                  // 2초마다
    lastMsg = now;
    int value = analogRead(A0);                // 0 ~ 1023
    snprintf(msg, 50, "%d", value);            // 숫자 → 문자열  (String(value).c_str() 도 가능)
    Serial.print("Publish sensor: ");
    Serial.println(msg);
    client.publish("sensor", msg);             // sensor 토픽에 게시
  }
}
````

### 06_mqtt_button_publish.ino {#f-07-arduino-06-mqtt-button-publish-06-mqtt-button-publish-ino}

`~/final/07_arduino/06_mqtt_button_publish/06_mqtt_button_publish.ino`

| 항목 | 내용 |
|---|---|
| **기능** | NodeMCU 버튼 누르면 button 토픽에 "pressed" publish → RPi LED 토글 — mqtt_esp8266 변형 |
| **핀** | 버튼 D1 ─ GND (INPUT_PULLUP) |
| **토픽** | 게시 button                 (RPi 쪽: 04_mqtt/06_mqtt_sub_led.py  또는 mosquitto_sub -t button) |
| **키워드** | 아두이노 NodeMCU MQTT 버튼 publish digitalRead INPUT_PULLUP pressed RPi LED 제어 |
| **업로드** | Tools &gt; Board &gt; NodeMCU 1.0 (ESP-12E Module), Tools &gt; Port &gt; COM#, → 버튼 |

````arduino
// 기능: NodeMCU 버튼 누르면 button 토픽에 "pressed" publish → RPi LED 토글 — mqtt_esp8266 변형
// 핀:   버튼 D1 ─ GND (INPUT_PULLUP)
// 토픽: 게시 button                 (RPi 쪽: 04_mqtt/06_mqtt_sub_led.py  또는 mosquitto_sub -t button)
// 키워드: 아두이노 NodeMCU MQTT 버튼 publish digitalRead INPUT_PULLUP pressed RPi LED 제어
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// 바꿀 곳: ssid, password, mqtt_server

#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";
const char* password = "ad123456789!";
const char* mqtt_server = "192.168.137.76";

int button_pin = D1;
int last_state = HIGH;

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

void reconnect() {
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
    } else {
      Serial.print("failed, rc=");
      Serial.println(client.state());
      delay(5000);
    }
  }
}

void setup() {
  pinMode(button_pin, INPUT_PULLUP);
  Serial.begin(115200);
  setup_wifi();
  client.setServer(mqtt_server, 1883);
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();

  int now_state = digitalRead(button_pin);
  if (last_state == HIGH && now_state == LOW) {   // 누른 순간
    client.publish("button", "pressed");
    Serial.println("Publish button: pressed");
    delay(200);                                    // 채터링 무시
  }
  last_state = now_state;
  delay(10);
}
````

### 07_mqtt_led_onoff.ino {#f-07-arduino-07-mqtt-led-onoff-07-mqtt-led-onoff-ino}

`~/final/07_arduino/07_mqtt_led_onoff/07_mqtt_led_onoff.ino`

| 항목 | 내용 |
|---|---|
| **기능** | inTopic 으로 "on"/"off" 문자열 받아 외부 LED(D0) 제어 + 바뀐 상태를 outTopic 에 publish — mqtt_esp8266 변형 |
| **핀** | LED D0 ─ 220Ω ─ GND  (외부 LED 는 HIGH 가 켜짐, 내장 LED 와 반대!) |
| **토픽** | 구독 inTopic / 게시 outTopic   (RPi: mosquitto_pub -t inTopic -m on   /  mosquitto_sub -t outTopic) |
| **키워드** | 아두이노 NodeMCU MQTT 문자열 비교 on off payload String strcmp 외부 LED 상태 응답 |
| **업로드** | Tools &gt; Board &gt; NodeMCU 1.0 (ESP-12E Module), Tools &gt; Port &gt; COM#, → 버튼 |

````arduino
// 기능: inTopic 으로 "on"/"off" 문자열 받아 외부 LED(D0) 제어 + 바뀐 상태를 outTopic 에 publish — mqtt_esp8266 변형
// 핀:   LED D0 ─ 220Ω ─ GND  (외부 LED 는 HIGH 가 켜짐, 내장 LED 와 반대!)
// 토픽: 구독 inTopic / 게시 outTopic   (RPi: mosquitto_pub -t inTopic -m on   /  mosquitto_sub -t outTopic)
// 키워드: 아두이노 NodeMCU MQTT 문자열 비교 on off payload String strcmp 외부 LED 상태 응답
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// 바꿀 곳: ssid, password, mqtt_server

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
````

## 10_sensor — 중간 범위 GPIO 센서 {#f-10-sensor}

### 01_led_blink.py {#f-10-sensor-01-led-blink-py}

`~/final/10_sensor/01_led_blink.py`

| 항목 | 내용 |
|---|---|
| **기능** | LED 1초 켜고 1초 끄기 10번 반복 (BCM) |
| **핀** | LED 4 |
| **키워드** | LED 깜빡 blink GPIO.output time.sleep for 기본 출력 |
| **실행** | ~/final/py 01_led_blink.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: LED 1초 켜고 1초 끄기 10번 반복 (BCM)
# 핀:   LED 4
# URL:  -
# 키워드: LED 깜빡 blink GPIO.output time.sleep for 기본 출력
# 실행: ~/final/py 01_led_blink.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/LED_Blink.py)

# =====================================================================
# [LED_Blink.py] LED를 1초 켜고 1초 끄기를 10번 반복
#
# 핵심 개념
#  - GPIO.output(핀, 1/0) : 1 = 3.3V 출력(켜짐), 0 = 0V 출력(꺼짐)
#  - time.sleep(초) 동안 프로그램이 멈춰서 기다림 → 그동안 다른 일을 못 함 (동기식)
#  - for문이 10번 끝나면 프로그램이 스스로 종료됨 (무한루프 아님)
# =====================================================================
# 필요한 모듈을 읽어옴
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정(BCM 모드)
led_pin = 4                # GPIO 4

# 불필요한 warning 제거
GPIO.setwarnings(False)
# GPIO 핀 번호 모드 설정
GPIO.setmode(GPIO.BCM)
# LED 핀을 출력으로 설정
GPIO.setup(led_pin, GPIO.OUT)

# 10번 반복문
for i in range(10):
    GPIO.output(led_pin, 1)     # LED 켜짐
    time.sleep(1)               # 1초동안 대기상태 (켜진 상태 유지)
    GPIO.output(led_pin, 0)     # LED 꺼짐 (슬라이드 주석: "LED 켜짐")
    time.sleep(1)               # 1초동안 대기상태 (꺼진 상태 유지)

GPIO.cleanup()                  # GPIO 설정 초기화
````

### 02_led_blink_board.py {#f-10-sensor-02-led-blink-board-py}

`~/final/10_sensor/02_led_blink_board.py`

| 항목 | 내용 |
|---|---|
| **기능** | LED 0.5초 간격 무한 깜빡 (BOARD 모드 8번 핀) |
| **핀** | LED BOARD 8번 (= BCM 14) |
| **키워드** | LED 깜빡 BOARD 모드 물리 핀 번호 initial LOW KeyboardInterrupt |
| **실행** | ~/final/py 02_led_blink_board.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: LED 0.5초 간격 무한 깜빡 (BOARD 모드 8번 핀)
# 핀:   LED BOARD 8번 (= BCM 14)
# URL:  -
# 키워드: LED 깜빡 BOARD 모드 물리 핀 번호 initial LOW KeyboardInterrupt
# 실행: ~/final/py 02_led_blink_board.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec3_Linux_Basics/led_ex01.py)

# =====================================================================
# [led_ex01.py] LED를 0.5초 간격으로 계속 깜빡이기 (GPIO 기본 출력)
#
# 핵심 개념
#  - GPIO.output(핀, HIGH/LOW) : 핀에 3.3V(켜짐) 또는 0V(꺼짐)를 직접 출력
#  - 켜고 끄는 "시간"은 time.sleep()이 정함 → 프로그램이 직접 기다려야 함 (동기식)
#    (PWM을 쓰면 기다리지 않고 백그라운드에서 깜빡이게 할 수 있음 → PWM_LED.py 참고)
#  - BOARD 모드: 핀 번호 = 보드에 적힌 물리적 순서 번호 (8번 핀 = BCM 기준 GPIO 14)
#    BCM 모드  : 핀 번호 = GPIO 번호 (Lec6 예제들은 모두 BCM 사용)
# =====================================================================
import RPi.GPIO as GPIO
import time

GPIO.setmode(GPIO.BOARD)        # 물리적 핀 순서 번호 사용

LED = 8                         # 보드의 8번 핀

GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)   # 출력으로 설정, 시작할 때는 꺼진 상태(LOW)

try:
    while 1:
        GPIO.output(LED, GPIO.HIGH)   # 켜기 (3.3V)
        time.sleep(0.5)               # 0.5초 동안 켜진 상태 유지

        GPIO.output(LED, GPIO.LOW)    # 끄기 (0V)
        time.sleep(0.5)               # 0.5초 동안 꺼진 상태 유지 → 주기 1초로 깜빡임
except KeyboardInterrupt:             # Ctrl+C를 누르면 여기로 와서 무한루프를 빠져나옴
    pass                              # (Ctrl+Z는 종료가 아니라 일시정지이므로 주의)

GPIO.cleanup()                        # 사용한 핀 설정 초기화 (다음 프로그램과 충돌 방지)
````

### 03_btn_polling.py {#f-10-sensor-03-btn-polling-py}

`~/final/10_sensor/03_btn_polling.py`

| 항목 | 내용 |
|---|---|
| **기능** | 버튼 눌렸는지 0.1초마다 확인 (Polling) |
| **핀** | 버튼 15 (pull-down) |
| **키워드** | 버튼 polling GPIO.input pull-down PUD_DOWN 스위치 |
| **실행** | ~/final/py 03_btn_polling.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 버튼 눌렸는지 0.1초마다 확인 (Polling)
# 핀:   버튼 15 (pull-down)
# URL:  -
# 키워드: 버튼 polling GPIO.input pull-down PUD_DOWN 스위치
# 실행: ~/final/py 03_btn_polling.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/Btn_Polling.py)

# =====================================================================
# [Btn_Polling.py] 버튼이 눌렸는지 0.1초마다 직접 확인 (Polling 방식)
#
# 핵심 개념
#  - Polling : 프로그램이 반복문에서 "눌렸어?"를 계속 물어보는 방식
#              → 구조는 단순하지만, 확인하는 순간에만 감지됨 (0.1초 사이의 짧은 입력은 놓칠 수 있음)
#              → 버튼을 누르고 있는 동안 0.1초마다 계속 "Button pushed!"가 출력됨
#  - 반대 개념 : Event(Callback) 방식 → Btn_callbak.py 참고
#  - pull-down : 버튼을 안 눌렀을 때 핀을 0V(LOW)로 고정시켜 줌
#                (설정 안 하면 핀이 떠 있어서(floating) 0/1이 제멋대로 읽힘)
#                → 버튼 안 누름 = 0, 누름 = 1(3.3V)
# =====================================================================
# 필요한 모듈을 읽어옴
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정
button_pin = 15 # GPIO 15

# 불필요한 warning 제거
GPIO.setwarnings(False)
# GPIO 핀 번호 모드 설정
GPIO.setmode(GPIO.BCM)

# button_pin(GPIO 15)을 입력으로 설정하고 pull-down 설정
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

while 1: # 무한루프 (polling 방식: 계속해서 입력을 확인함)
    # 만약 button_pin(GPIO 15)에 3.3V(GPIO.HIGH, 1)가 입력되면 "Button pushed!"를 화면에 출력함
    if GPIO.input(button_pin) == GPIO.HIGH:
        print("Button pushed!")
    time.sleep(0.1) # 0.1초 기다림 (없으면 CPU를 100% 사용하며 엄청 빠르게 반복함)

# ※ 위가 무한루프라서 이 줄은 실행되지 않음 (Ctrl+C 시 에러로 종료됨)
#   정리까지 하려면 try / except KeyboardInterrupt 로 감싸야 함
GPIO.cleanup()
````

### 04_btn_callback.py {#f-10-sensor-04-btn-callback-py}

`~/final/10_sensor/04_btn_callback.py`

| 항목 | 내용 |
|---|---|
| **기능** | 버튼 누를 때마다 LED 토글 (Event + Callback, global) |
| **핀** | 버튼 15  LED 4 |
| **키워드** | 버튼 콜백 callback add_event_detect RISING bouncetime global 토글 이벤트 |
| **실행** | ~/final/py 04_btn_callback.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 버튼 누를 때마다 LED 토글 (Event + Callback, global)
# 핀:   버튼 15  LED 4
# URL:  -
# 키워드: 버튼 콜백 callback add_event_detect RISING bouncetime global 토글 이벤트
# 실행: ~/final/py 04_btn_callback.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/Btn_callbak.py)

# =====================================================================
# [Btn_callbak.py] 버튼을 누를 때마다 LED를 켜고/끄기 (Event + Callback 방식)
#
# 핵심 개념
#  - Event 방식 : "버튼 신호가 0→1로 바뀌면 이 함수를 불러줘"라고 미리 등록해 두는 방식
#                 → 신호 감지는 RPi.GPIO 내부 스레드가 백그라운드에서 해 줌 (비동기식)
#                 → 메인 코드는 다른 일을 하거나 그냥 쉬고 있어도 됨
#  - Callback  : 이벤트가 발생했을 때 "대신 호출되는" 함수 (여기선 button_callback)
#  - RISING    : 0 → 1 로 바뀌는 순간 (버튼을 "누르는 순간" 1번만 감지)
#                FALLING = 1 → 0 (떼는 순간), BOTH = 둘 다
#  - bouncetime: 버튼은 누를 때 접점이 미세하게 여러 번 떨려서(채터링) 0/1이 여러 번 바뀜
#                → 300ms 안에 다시 들어온 신호는 무시해서 1번 누름 = 1번 실행 되도록 함
#  - Polling 방식(Btn_Polling.py)과 비교: 놓치는 입력이 없고, 누르는 순간 딱 1번만 반응
# =====================================================================
# 필요한 모듈을 읽어옴
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정
button_pin = 15
led_pin = 4

# 불필요한 warning 제거
GPIO.setwarnings(False)
# GPIO 핀 번호 모드 설정
GPIO.setmode(GPIO.BCM)

# button_pin(GPIO 15)을 입력으로 설정하고 pull-down 설정 (안 누름 = 0, 누름 = 1)
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

# led_pin(GPIO 4)을 출력으로 설정
GPIO.setup(led_pin, GPIO.OUT)

# boolean 변수 설정 (현재 LED 상태를 기억하는 변수)
light_on = False

# button_callback 함수를 정의
# channel: 이벤트가 발생한 핀 번호가 자동으로 들어옴 (여기선 15)
def button_callback(channel):
    global light_on                   # 함수 내에서 변수 light_on를 수정하기 위해 global 변수로 선언
    if light_on == False:             # LED가 꺼져 있을 때
        GPIO.output(led_pin, 1)       # LED 켬
        print("LED ON!")
    else:                             # LED가 켜져 있을 때
        GPIO.output(led_pin, 0)       # LED 끔
        print("LED OFF!")
    light_on = not light_on           # False <=> True swapping

# Event handling 방식으로 GPIO 15(button_pin) 핀에 들어오는 입력이 0에서 1로 변하는 rising event를
# 감지하면 button_callback 함수를 실행함. 300ms bounce time을 설정하여 잘못된 신호를 방지함
# ※ 이 줄은 "등록"만 하고 바로 다음 줄로 넘어감 (여기서 기다리지 않음)
GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)

while 1:              # 무한루프 (프로그램을 종료시키지 않고 event가 발생하면 button_callback 함수를 실행함)
    time.sleep(0.1)              # 0.1초 기다림 (메인은 그냥 살아만 있으면 됨, 버튼 감지는 백그라운드가 담당)

# ※ 위가 무한루프라서 이 줄은 실행되지 않음 (Ctrl+C 시 에러로 종료됨)
GPIO.cleanup()
````

### 05_pwm_led.py {#f-10-sensor-05-pwm-led-py}

`~/final/10_sensor/05_pwm_led.py`

| 항목 | 내용 |
|---|---|
| **기능** | PWM 듀티비로 LED 밝기 서서히 밝게/어둡게 |
| **핀** | LED 20 (PWM 50Hz) |
| **키워드** | PWM LED 밝기 듀티비 ChangeDutyCycle fade 1Hz 깜빡 |
| **실행** | ~/final/py 05_pwm_led.py   (종료 Ctrl+C) |
| **메모** | ~/docs 원본의 듀티 1000 실험 부분을 슬라이드 원본 fade 코드로 바꿈 |

````python
#-*-coding:utf-8-*-
# 기능: PWM 듀티비로 LED 밝기 서서히 밝게/어둡게
# 핀:   LED 20 (PWM 50Hz)
# URL:  -
# 키워드: PWM LED 밝기 듀티비 ChangeDutyCycle fade 1Hz 깜빡
# 실행: ~/final/py 05_pwm_led.py   (종료 Ctrl+C)
# 메모: ~/docs 원본의 듀티 1000 실험 부분을 슬라이드 원본 fade 코드로 바꿈
# (원본: ~/docs/Lec6_GPIO_Sensors/PWM_LED.py)

# =====================================================================
# [PWM_LED.py] PWM으로 LED 밝기 조절하기
#
# 핵심 개념 ─ PWM(Pulse Width Modulation)
#  - 핀을 아주 빠르게 켜고/끄기를 반복해서 "평균 전압"을 조절하는 방법
#  - 주파수(Hz) : 1초에 켜고/끄기를 몇 번 반복하는지   (주기 = 1 / 주파수)
#  - 듀티비(%)  : 한 주기 중에서 "켜져 있는 시간의 비율" (0 ~ 100 만 가능)
#
#      주파수   주기     듀티비   눈에 보이는 결과
#      50Hz    0.02초    50     0.01초 켜짐/0.01초 꺼짐 → 너무 빨라서 "절반 밝기"로 보임
#      50Hz    0.02초   100     계속 켜짐 → 최대 밝기
#      1Hz     1초       50     0.5초 켜짐/0.5초 꺼짐 → 눈에 보이는 "깜빡임"
#
#  - 듀티비 100 은 "1초 동안 켜짐"이 아니라 "계속 켜짐"을 뜻함
#    얼마 동안 켜져 있을지는 다음 ChangeDutyCycle()까지의 시간 = time.sleep()이 정함
#
# 핵심 개념 ─ PWM은 비동기식
#  - p.start() 하는 순간 RPi.GPIO 내부에 별도 스레드가 생겨서 핀을 계속 켜고/끔
#  - p.ChangeDutyCycle() 은 "설정값만 바꾸고 바로 다음 줄로" 넘어감 (기다리지 않음)
#    → 그래서 PWM 깜빡임 중에도 메인 코드는 센서 측정 등 다른 일을 할 수 있음
#  - p.stop() 으로 이 스레드를 멈춤 → 프로그램 끝에서 꼭 호출
#  - RPi.GPIO의 PWM은 "소프트웨어" PWM이라 CPU가 바쁘면 타이밍이 약간 흔들릴 수 있음
# =====================================================================
# 필요한 라이브러리를 불러옵니다.
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정
led_pin = 20

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# GPIO 20번(led_pin) 핀을 출력으로 설정 (슬라이드 원문: "GPIO 18번")
GPIO.setup(led_pin, GPIO.OUT)

# PWM 인스턴스 p를 만들고 GPIO 20번(led_pin)을 PWM 핀으로 설정하고 주파수는 50Hz으로 설정
# (50Hz는 깜빡임이 눈에 안 보일 만큼 빠름 → 듀티비로 "밝기"를 조절하는 용도)
p = GPIO.PWM(led_pin, 50)

# duty cycle을 0으로 설정하여 PWM 시작 (이때부터 백그라운드 스레드가 동작, 0이라 아직 꺼진 상태)
p.start(0)

# [슬라이드 원본 예제] 밝기가 서서히 밝아졌다 어두워지기를 반복 (한 번 올라가는 데 21단계 x 0.1초 = 약 2초)
try:
    while 1:
        for dc in range(0, 101, 5):     # dc의 값은 0에서 100까지 5만큼 증가
            p.ChangeDutyCycle(dc)       # dc의 값으로 duty cycle 변경
            time.sleep(0.1)             # 0.1초 딜레이
        for dc in range(100, -1, -5):   # dc의 값은 100에서 0까지 5만큼 감소
            p.ChangeDutyCycle(dc)       # dc의 값으로 duty cycle 변경
            time.sleep(0.1)             # 0.1초 딜레이
except KeyboardInterrupt:               # 키보드 Ctrl+C 눌렀을 때 예외발생
    pass                                # 무한반복을 빠져나와 아래의 코드를 실행

# [1초 켜고 1초 끄기로 바꾸려면] PWM(led_pin, 1) + p.ChangeDutyCycle(50)  또는  아래처럼
#     p.ChangeDutyCycle(100); time.sleep(1); p.ChangeDutyCycle(0); time.sleep(1)
#     ⚠ 듀티비는 0~100 만 가능 (1000 넣으면 ValueError)
p.stop()                                # PWM 종료 (백그라운드 스레드 정지)
GPIO.cleanup()                          # GPIO 설정을 초기화
````

### 06_pwm_buzzer.py {#f-10-sensor-06-pwm-buzzer-py}

`~/final/10_sensor/06_pwm_buzzer.py`

| 항목 | 내용 |
|---|---|
| **기능** | PWM 주파수로 부저 도레미파솔라시도 |
| **핀** | 부저 18 |
| **키워드** | 부저 buzzer PWM 주파수 ChangeFrequency 음계 도레미 |
| **실행** | ~/final/py 06_pwm_buzzer.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: PWM 주파수로 부저 도레미파솔라시도
# 핀:   부저 18
# URL:  -
# 키워드: 부저 buzzer PWM 주파수 ChangeFrequency 음계 도레미
# 실행: ~/final/py 06_pwm_buzzer.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/PWM_Buzzer.py)

# =====================================================================
# [PWM_Buzzer.py] PWM 주파수를 바꿔서 부저로 도레미파솔라시도 연주
#
# 핵심 개념
#  - 부저에서는 PWM "주파수 = 소리의 높이(음계)"
#      262Hz = 도, 294Hz = 레 ... 523Hz = 높은 도
#  - 듀티비는 소리의 세기/음색에 영향 (여기선 10%로 고정, 0이면 소리 안 남)
#  - LED(PWM_LED.py)는 "듀티비"를 바꿔서 밝기 조절, 부저는 "주파수"를 바꿔서 음 조절
#  - ChangeFrequency()도 ChangeDutyCycle()처럼 값만 바꾸고 바로 리턴 (비동기식)
#    → 한 음을 얼마나 길게 낼지는 time.sleep(speed)가 정함
# =====================================================================
# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 사용할 GPIO 핀 번호 설정
bz_pin = 18

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# GPIO 18번 핀을 출력으로 설정
GPIO.setup(bz_pin, GPIO.OUT)

# PWM 인스턴스 p를 만들고 GPIO 18번을 PWM 핀으로 설정하고 주파수는 100Hz으로 설정
# (시작 주파수일 뿐, 아래 반복문에서 계속 바뀜)
p = GPIO.PWM(bz_pin, 100)

# 4옥타브 도~시, 5옥타브 도의 주파수
Frq = [ 262, 294, 330, 349, 392, 440, 493, 523 ]
speed = 0.5                                      # 음과 음 사이의 연주시간 설정 (0.5초)

p.start(10)                                # duty cycle을 10으로 설정하여 PWM 시작 (이때부터 소리 남)

try:
    while 1:
        for fr in Frq:
            p.ChangeFrequency(fr)          # 주파수 변경 = 음 바꾸기 (바로 다음 줄로 넘어감)
            time.sleep(speed)              # speed 초만큼 딜레이 (0.5s) = 이 음을 0.5초 동안 유지
except KeyboardInterrupt:                  # 키보드 Ctrl+C 눌렀을때 예외발생
    pass                                   # 무한반복을 빠져나와 아래의 코드를 실행

p.stop()                                   # PWM 종료 (소리 멈춤)
GPIO.cleanup()                             # GPIO 설정 초기화
````

### 07_pwm_servo.py {#f-10-sensor-07-pwm-servo-py}

`~/final/10_sensor/07_pwm_servo.py`

| 항목 | 내용 |
|---|---|
| **기능** | PWM 듀티비로 서보 90 → 180 → 0도 |
| **핀** | 서보 18 (50Hz) |
| **키워드** | 서보 servo 모터 각도 듀티비 2.5 7.5 12.5 |
| **실행** | ~/final/py 07_pwm_servo.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: PWM 듀티비로 서보 90 → 180 → 0도
# 핀:   서보 18 (50Hz)
# URL:  -
# 키워드: 서보 servo 모터 각도 듀티비 2.5 7.5 12.5
# 실행: ~/final/py 07_pwm_servo.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/PWM_Servo.py)

# =====================================================================
# [PWM_Servo.py] PWM 듀티비로 서보모터 각도 제어 (90도 → 180도 → 0도 반복)
#
# 핵심 개념
#  - 서보모터는 50Hz(주기 20ms) 신호에서 "켜져 있는 시간(펄스 폭)"을 보고 각도를 정함
#
#      듀티비    켜진 시간 (20ms x 듀티비)    각도
#       2.5%        0.5ms                    0도
#       7.5%        1.5ms                   90도
#      12.5%        2.5ms                  180도
#
#    → 각도와 듀티비 공식: duty = 2.5 + (각도 / 180) * 10
#  - LED에서는 듀티비 = 밝기, 서보에서는 듀티비 = 각도 (같은 PWM, 다른 의미)
#  - ChangeDutyCycle()은 바로 리턴되고 모터는 그 뒤에 움직이기 시작함
#    → time.sleep(1)은 모터가 실제로 그 각도까지 돌아갈 시간을 주는 것
#  - 모터마다 0.5~2.5ms 범위가 조금씩 달라서 끝 각도에서 "지지직" 떨면 2.5/12.5를 약간 안쪽으로 조절
# =====================================================================
# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 서보모터를 PWM으로 제어할 GPIO 핀 번호 설정
SERVO_PIN = 18

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# GPIO 18번 핀을 출력으로 설정
GPIO.setup(SERVO_PIN, GPIO.OUT)

# PWM 인스턴스 servo를 만들고 GPIO 18번을 PWM 핀으로 설정하고 주파수는 50Hz으로 설정 (서보 표준 주파수)
servo = GPIO.PWM(SERVO_PIN,50)
# duty cycle을 0으로 설정하여 PWM 시작 (0 = 신호 없음 → 모터가 힘을 주지 않음)
servo.start(0)

try:
    while True:
        # duty cycle를 변경하여 서보모터를 원하는 만큼 움직임
        servo.ChangeDutyCycle(7.5)  # 90도  (1.5ms 펄스)
        time.sleep(1)               # 모터가 돌아갈 시간
        servo.ChangeDutyCycle(12.5) # 180도 (2.5ms 펄스)
        time.sleep(1)
        servo.ChangeDutyCycle(2.5)  # 0도   (0.5ms 펄스)
        time.sleep(1)

except KeyboardInterrupt:
        servo.stop()
        GPIO.cleanup()
````

### 08_ultrasonic.py {#f-10-sensor-08-ultrasonic-py}

`~/final/10_sensor/08_ultrasonic.py`

| 항목 | 내용 |
|---|---|
| **기능** | 초음파로 거리 측정 0.4초 간격 출력 |
| **핀** | TRIG 23  ECHO 24 |
| **키워드** | 초음파 HC-SR04 거리 cm TRIG ECHO 34000 |
| **실행** | ~/final/py 08_ultrasonic.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 초음파로 거리 측정 0.4초 간격 출력
# 핀:   TRIG 23  ECHO 24
# URL:  -
# 키워드: 초음파 HC-SR04 거리 cm TRIG ECHO 34000
# 실행: ~/final/py 08_ultrasonic.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/HC_SR04.py)

# =====================================================================
# [HC_SR04.py] 초음파 센서로 물체까지의 거리 측정 (0.4초 간격)
#
# 핵심 개념 ─ 측정 순서
#  1) TRIG 핀에 10us 동안 HIGH → 센서가 초음파(40kHz)를 발사함
#  2) 발사하는 순간 ECHO 핀이 HIGH가 되고, 반사파가 돌아오면 LOW로 떨어짐
#        ECHO: ___|‾‾‾‾‾‾‾‾‾‾‾‾‾|___
#                start          stop      → HIGH였던 시간 = 초음파 왕복 시간
#  3) 거리 = 왕복 시간 x 음속 / 2
#     - 음속 ≈ 340m/s = 34000cm/s (실온 기준 약 34300cm/s)
#     - "/ 2" 는 갔다가 돌아온 거리이므로 편도로 나누는 것
#     - 예) 왕복 0.001초 → 0.001 x 34000 / 2 = 17cm
#
#  - 이 방식은 while문으로 ECHO를 계속 확인하는 Polling 방식임
# =====================================================================
# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# trigger 핀과 echo 핀의 GPIO 핀 번호 설정
TRIG = 23     # 출력: 초음파 발사 명령
ECHO = 24     # 입력: 초음파가 돌아왔는지 신호
print("Distance measurement in process")

# trigger 핀과 echo 핀을 각각 출력과 입력으로 설정
GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)

# trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)
GPIO.output(TRIG, False)
print("Waiting for sensor to settle")
time.sleep(2)                 # 센서가 안정될 때까지 2초 대기

try:
    while True:
        GPIO.output(TRIG, True)            # trigger 핀으로부터 3.3V(1, True) 출력 (초음파 발사)
        time.sleep(0.00001)                # 10us 기다림
        GPIO.output(TRIG, False)           # trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)

        start = stop = time.time()         # 아래 while문이 한 번도 안 돌 때 NameError 방지
        while GPIO.input(ECHO) == False:   # echo 핀에 0V(0, False) 입력될 경우
            start = time.time()            # time.time(): 1970년 1월 1일 0시 0분 0초이후 경과한 시간을 초단위로 반환
                                           # → ECHO가 HIGH로 바뀌기 직전까지 계속 갱신 = 발사 시각
        while GPIO.input(ECHO) == True:    # echo 핀에 3.3V(1, True) 입력될 경우 (물체에 반사되어 초음파 수신)
            stop = time.time()             # → ECHO가 LOW로 떨어지기 직전까지 계속 갱신 = 수신 시각

        check_time = stop - start              # 초음파가 발사되어 수신될 때까지 걸린 시간 (왕복)
        distance = check_time * 34000 / 2      # 초음파센서와 물체와의 거리 계산 (cm, 왕복이므로 /2)
        print("Distance : %.1f cm"%(distance))
        time.sleep(0.4)                        # 0.4초 간격으로 센서 측정
except KeyboardInterrupt:
    print("Measurement stopped by User")
    GPIO.cleanup()
````

### 09_pir.py {#f-10-sensor-09-pir-py}

`~/final/10_sensor/09_pir.py`

| 항목 | 내용 |
|---|---|
| **기능** | PIR 인체 감지 → 감지 노란 LED / 미감지 빨간 LED |
| **핀** | PIR 4  LED_R 20  LED_Y 21 |
| **키워드** | PIR HC-SR501 인체 움직임 감지 모션 |
| **실행** | ~/final/py 09_pir.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: PIR 인체 감지 → 감지 노란 LED / 미감지 빨간 LED
# 핀:   PIR 4  LED_R 20  LED_Y 21
# URL:  -
# 키워드: PIR HC-SR501 인체 움직임 감지 모션
# 실행: ~/final/py 09_pir.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/HC_SR501.py)

# =====================================================================
# [HC_SR501.py] PIR(인체 감지) 센서로 움직임 감지 → 감지되면 노란색, 아니면 빨간색 LED
#
# 핵심 개념
#  - PIR 센서는 사람/동물이 내는 적외선(열)의 "변화"를 감지함 → 가만히 있으면 감지 안 될 수 있음
#  - 출력은 디지털: 감지 = 3.3V(1), 미감지 = 0V(0) → GPIO.input()으로 바로 읽음 (ADC 불필요)
#  - 센서 뒷면 가변저항 2개로 감도(거리)와 감지 후 HIGH 유지 시간을 조절할 수 있음
#    → 한 번 감지되면 몇 초 동안 계속 1이 나오는 건 정상
#  - 전원을 켠 직후에는 센서가 안정화되는 시간이 필요 (그래서 time.sleep(5))
# =====================================================================

# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 노란색 LED, 빨간색 LED, PIR 센서의 GPIO 핀 번호 설정
led_R = 20
led_Y = 21
sensor = 4

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# LED의 GPIO 핀(led_R, led_Y)을 출력으로 설정하고 PIR 센서의 GPIO 핀(sensor)을 입력으로 설정
GPIO.setup(led_R, GPIO.OUT)
GPIO.setup(led_Y, GPIO.OUT)
GPIO.setup(sensor, GPIO.IN)

print("PIR Ready ....")
time.sleep(5)                          # PIR 센서 준비 시간

try:
    while True:
        # PIR 센서는 사람의 움직임을 감지한 경우 3.3V(high 신호,1)을 출력하므로 PIR 센서의 GPIO 핀(sensor)은 3.3V(high 신호,1)을 입력받음
        if GPIO.input(sensor) == 1:
            GPIO.output(led_Y, 1)            # 노란색 LED 켬
            GPIO.output(led_R, 0)            # 빨간색 LED 끔
            print("Motion Detected !")
            time.sleep(0.2)
        # PIR 센서는 사람의 움직임을 감지하지 못한 경우 0V(low 신호,0)을 출력하므로 PIR 센서의 GPIO 핀(sensor)은 0V(low 신호,0)을 입력받음
        # (if/else가 아니라 if를 두 번 쓴 것이라 센서 값을 매번 새로 읽음)
        if GPIO.input(sensor) == 0:
            GPIO.output(led_R, 1)            # 빨간색 LED 켬
            GPIO.output(led_Y, 0)            # 노란색 LED 끔
            print("Motion Not Detected !")
            time.sleep(0.2)
except KeyboardInterrupt:
    print("Stopped by User")
    GPIO.cleanup()
````

### 10_mcp3008_pot.py {#f-10-sensor-10-mcp3008-pot-py}

`~/final/10_sensor/10_mcp3008_pot.py`

| 항목 | 내용 |
|---|---|
| **기능** | 가변저항 값을 MCP3008 로 읽기 (0~1023) |
| **핀** | MCP3008 CH0 (SPI CE0) |
| **키워드** | MCP3008 ADC readadc spidev 가변저항 포텐셔미터 아날로그 |
| **실행** | ~/final/py 10_mcp3008_pot.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 가변저항 값을 MCP3008 로 읽기 (0~1023)
# 핀:   MCP3008 CH0 (SPI CE0)
# URL:  -
# 키워드: MCP3008 ADC readadc spidev 가변저항 포텐셔미터 아날로그
# 실행: ~/final/py 10_mcp3008_pot.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/MCP_3008.py)

# =====================================================================
# [MCP_3008.py] 가변저항(포텐셔미터) 값을 MCP3008(ADC)로 읽기
#
# 핵심 개념 ─ 왜 MCP3008이 필요한가?
#  - 라즈베리파이 GPIO는 0 또는 1(디지털)만 읽을 수 있고, 아날로그 전압(예: 1.7V)은 못 읽음
#  - MCP3008 = 10비트 ADC(아날로그 → 디지털 변환기), 입력 채널 8개(CH0~CH7)
#  - 0V ~ 3.3V 전압을 0 ~ 1023 정수로 바꿔 줌  (10비트 → 2^10 = 1024단계)
#      0V → 0,   1.65V → 약 512,   3.3V → 1023
#      실제 전압으로 바꾸려면: 전압 = 값 / 1023 * 3.3
#  - 라즈베리파이와 MCP3008은 SPI 통신으로 데이터를 주고받음 (SPI를 먼저 Enable 해야 함)
#
# 핵심 개념 ─ readadc() 안에서 주고받는 3바이트
#  보내는 값:  [ 1 ,  (8+채널) << 4 ,  0 ]
#    - 1           : 시작 비트 ("이제 변환 시작해")
#    - (8+채널)<<4 : 8 = 0b1000 → 맨 앞 1은 single-ended 모드, 뒤 3비트가 채널 번호
#                    예) 채널 2 → 8+2 = 0b1010 → <<4 하면 0b1010_0000
#    - 0           : 결과를 받아오기 위한 빈 바이트
#  받는 값 r:  [ 무시 ,  ......XX ,  XXXXXXXX ]
#    - r[1] & 3     : r[1]의 하위 2비트만 남김 (0b11 = 3) → 결과의 상위 2비트
#    - << 8         : 그 2비트를 앞으로 8칸 밀어서 자리 만들기
#    - + r[2]       : 하위 8비트를 붙임 → 총 10비트 (0~1023)
#    (비트 연산 <<, &, | 는 bit_operations_repl.txt 참고)
# =====================================================================
# 필요한 라이브러리를 불러옴
import spidev
import time

# 딜레이 시간(센서 측정 간격)
delay = 0.5
# MCP3008 채널중 센서에 연결한 채널 설정
pot_channel = 0

# SPI 인스턴스 spi 생성
spi = spidev.SpiDev()
# SPI 통신 시작 (버스 0, CE0 핀에 연결된 장치 = MCP3008)
spi.open(0,0)
# SPI 통신 속도 설정 (100kHz)
spi.max_speed_hz = 100000

# MCP3008의 0~7까지 8개의 채널에 입력된 아날로그 전압값을 MCP3008이 디지털값으로 변환하여 SPI 통신을 통해
# MCP3008에서 라즈베리 파이로 읽어옴
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:           # 채널은 0~7만 존재
        return -1
    r = spi.xfer2([1, (8+adcnum) << 4, 0]) # MCP3008의 adcnum번 채널에 입력된 아날로그 전압값을 MCP3008이 디지털로
                                           # 변환한 값을 SPI 통신을 통해 라즈베리 파이로 읽어옴
                                           # (xfer2: 3바이트를 보내면서 동시에 3바이트를 받음)
    data = ((r[1] & 3) << 8) + r[2]
    return data # r[0]은 무시됨, r[1]의 하위 2비트는 ADC 값의 상위 2비트가 되고 r[2]의 8비트는 ACD 데이터의 하위 8비트가 됨
                # 이 비트들을 합쳐서 총 10비트의 데이터가 최종적으로 MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값이 됨

while True:
    # readadc 함수로 pot_channel의 SPI 데이터를 읽어옴
    pot_value = readadc(pot_channel) # pot_value: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값 (0~1023)
    print("-----------------------------")
    print("POT Value: %d"%(pot_value))   # 가변저항을 돌리면 0 ~ 1023 사이에서 값이 변함
    time.sleep(delay) # delay 시간만큼 기다림
````

### 11_ldr.py {#f-10-sensor-11-ldr-py}

`~/final/10_sensor/11_ldr.py`

| 항목 | 내용 |
|---|---|
| **기능** | 조도센서(LDR) 값을 MCP3008 로 읽기 |
| **핀** | LDR → MCP3008 CH0 |
| **키워드** | LDR 조도 빛 밝기 어두움 MCP3008 readadc |
| **실행** | ~/final/py 11_ldr.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 조도센서(LDR) 값을 MCP3008 로 읽기
# 핀:   LDR → MCP3008 CH0
# URL:  -
# 키워드: LDR 조도 빛 밝기 어두움 MCP3008 readadc
# 실행: ~/final/py 11_ldr.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/LDR.py)

# =====================================================================
# [LDR.py] 조도 센서(LDR, 빛에 따라 저항이 변하는 소자) 값을 MCP3008로 읽기
#
# 핵심 개념
#  - LDR은 밝을수록 저항이 작아지고, 어두울수록 저항이 커짐
#  - 저항 변화 → (다른 저항과 전압 분배) → 전압 변화 → MCP3008이 0~1023 숫자로 변환
#  - 밝을 때 값이 커지는지 작아지는지는 LDR을 3.3V 쪽에 연결했는지 GND 쪽에 연결했는지에 따라 반대가 됨
#    → 손으로 가려 보면서 어느 방향인지 확인
#  - 코드 구조는 MCP_3008.py와 완전히 같고, 연결한 센서만 다름
#    (readadc() 함수와 SPI 설명은 MCP_3008.py 맨 위 주석 참고)
# =====================================================================
# 필요한 라이브러리를 불러옴
import spidev
import time

# 딜레이 시간(센서 측정 간격)
delay = 0.5
# MCP3008 채널중 센서에 연결한 채널 설정
ldr_channel = 0

# SPI 인스턴스 spi 생성
spi = spidev.SpiDev()
# SPI 통신 시작
spi.open(0,0)
# SPI 통신 속도 설정
spi.max_speed_hz = 100000

# MCP3008의 0~7까지 8개의 채널에 입력된 아날로그 전압값을 MCP3008이 디지털값으로 변환하여 SPI 통신을 통해
# MCP3008에서 라즈베리 파이로 읽어옴
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8+adcnum) << 4, 0]) # MCP3008의 adcnum번 채널에 입력된 아날로그 전압값을 MCP3008이 디지털로
                                           # 변환한 값을 SPI 통신을 통해 라즈베리 파이로 읽어옴
    data = ((r[1] & 3) << 8) + r[2]    # data: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값
    return data # r[0]은 무시됨, r[1]의 하위 2비트는 ADC 값의 상위 2비트가 되고 r[2]의 8비트는 ACD 데이터의 하위 8비트가 됨
                # 이 비트들을 합쳐서 총 10비트의 데이터가 최종적으로 MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값이 됨

while True:
    # readadc 함수로 ldr_channel의 SPI 데이터를 읽어옴
    ldr_value = readadc(ldr_channel) # ldr_value: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값 (0~1023)
    print("-----------------------------")
    print("LDR Value: %d"%(ldr_value))
    time.sleep(delay) # delay 시간만큼 기다림
````

### 12_joystick.py {#f-10-sensor-12-joystick-py}

`~/final/10_sensor/12_joystick.py`

| 항목 | 내용 |
|---|---|
| **기능** | 조이스틱 X, Y, SW 값을 MCP3008 로 읽기 |
| **핀** | SW CH0  Y CH1  X CH2 |
| **키워드** | 조이스틱 joystick X축 Y축 스위치 MCP3008 |
| **실행** | ~/final/py 12_joystick.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 조이스틱 X, Y, SW 값을 MCP3008 로 읽기
# 핀:   SW CH0  Y CH1  X CH2
# URL:  -
# 키워드: 조이스틱 joystick X축 Y축 스위치 MCP3008
# 실행: ~/final/py 12_joystick.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/Joystick.py)

# =====================================================================
# [Joystick.py] 조이스틱의 X축, Y축, 스위치 값을 MCP3008로 읽기
#
# 핵심 개념
#  - 조이스틱 = 가변저항 2개(X축, Y축) + 누르는 버튼 1개
#  - X, Y는 아날로그 → MCP3008 채널 2개로 읽음 (0 ~ 1023)
#      가운데(손 뗌) ≈ 512 근처, 한쪽 끝 ≈ 0, 반대쪽 끝 ≈ 1023
#  - 스위치(SW)도 ADC 채널로 읽음 → 누르면 0 근처, 안 누르면 큰 값
#  - 채널 하나만 읽던 MCP_3008.py와 달리, readadc()를 채널 번호만 바꿔서 3번 호출하는 구조
#    (readadc() 함수와 SPI 설명은 MCP_3008.py 맨 위 주석 참고)
# =====================================================================
import spidev
import time

delay = 0.5                 # 측정 간격 0.5초

# MCP3008 채널 설정 (조이스틱의 각 핀을 MCP3008 어느 채널에 꽂았는지)
sw_channel = 0
vrx_channel = 2
vry_channel = 1

spi = spidev.SpiDev()       # SPI 인스턴스 생성
spi.open(0,0)               # SPI 통신 시작
spi.max_speed_hz = 100000   # SPI 통신 속도 설정

# adcnum번 채널의 아날로그 전압을 0~1023 디지털 값으로 읽어 옴
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1

    r = spi.xfer2([1, (8+adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

while True:
    # 스위치, X, Y 축 포지션에 따른 디지털 전압값
    sw_val = readadc(sw_channel)
    vrx_pos = readadc(vrx_channel)
    vry_pos = readadc(vry_channel)

    # 화면 출력
    print("X : {}, Y: {}, SW: {}".format(vrx_pos,vry_pos,sw_val))
    time.sleep(delay)
````

### 13_oled_joystick.py {#f-10-sensor-13-oled-joystick-py}

`~/final/10_sensor/13_oled_joystick.py`

| 항목 | 내용 |
|---|---|
| **기능** | 조이스틱 값을 터미널과 OLED 에 출력 |
| **핀** | MCP3008(SW CH0 Y CH1 X CH2) + OLED I2C(SDA SCL, 0x3C) |
| **키워드** | OLED SSD1306 I2C 화면 출력 draw.text 조이스틱 PIL Image |
| **실행** | ~/final/py 13_oled_joystick.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: 조이스틱 값을 터미널과 OLED 에 출력
# 핀:   MCP3008(SW CH0 Y CH1 X CH2) + OLED I2C(SDA SCL, 0x3C)
# URL:  -
# 키워드: OLED SSD1306 I2C 화면 출력 draw.text 조이스틱 PIL Image
# 실행: ~/final/py 13_oled_joystick.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/OLED_MCP3008_joystick.py)

# =====================================================================
# [OLED_MCP3008_joystick.py] 조이스틱 값을 읽어서 터미널과 OLED 화면에 함께 출력
#
# 핵심 개념
#  - 통신 2개를 동시에 사용
#      MCP3008(조이스틱 값 읽기) ↔ SPI 통신   (Joystick.py와 같은 부분)
#      SSD1306 OLED(화면 출력)    ↔ I2C 통신   (SDA, SCL 두 선, 주소 0x3C)
#  - OLED에 그리는 순서 (PIL 라이브러리 사용)
#      1) Image.new()로 "메모리 속 빈 그림판"을 만듦 (화면 크기 128x64, 흑백 '1' 모드)
#      2) draw.text() / draw.rectangle()로 그림판에 그림   → 아직 화면에는 안 보임
#      3) display.image(image)로 그림판을 OLED에 넘기고, display.show()로 실제 화면에 표시
#  - 색: 0 = 검정(꺼짐), 255 = 흰색(켜짐)
#  - 글자 한 줄 높이가 8픽셀이라 y, y+8, y+16 으로 3줄을 씀
#  - 가상 환경(.venv)에 adafruit-circuitpython-ssd1306, spidev, pillow 설치 후 실행
#    (terminal_commands.sh의 OLED 부분 참고)
# =====================================================================

# 필요한 라이브러리를 불러옴
import time
import spidev
import adafruit_ssd1306
from PIL import Image, ImageDraw, ImageFont
from board import SCL, SDA
import busio

# adcnum번 채널의 아날로그 전압을 0~1023 디지털 값으로 읽어 옴 (설명은 MCP_3008.py 참고)
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1

    r = spi.xfer2([1, (8+adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

# MCP3008 채널 설정
sw_channel = 0
vrx_channel = 2
vry_channel = 1

spi = spidev.SpiDev()
spi.open(0,0)
spi.max_speed_hz = 100000


# I2C interface 생성
i2c = busio.I2C(SCL, SDA)

# 해상도가 128 X 64 픽셀인 SSD1306 OLED class의 인스턴스 display 생성(addr = 연결된 OLED 주소)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
#display = adafruit_ssd1306.SSD1306_I2C(128, 32, i2c, addr=0x3C)

# OLED 화면 초기화
display.fill(0)
# 갱신된 픽셀들로 구성된 OLED 화면 보여줌
display.show()

# OLED 화면에 출력할 직사각형과 문자열의 left top corner 위치(x,y) 설정
x = 0
padding = -2
y = padding

# OLED 화면에 출력할 문자열의 폰트 설정
font = ImageFont.load_default()

# 주워진 mode('1';흑백화면)과 크기(width,height)를 가지고 이미지 생성
width = display.width
height = display.height
image = Image.new('1', (width, height))

# 이미지 상에 그리기를 수행할 object 생성
draw = ImageDraw.Draw(image)

# 이미지상에 직사각형 그리기[위치와 크기, 윤곽선색(outline), 채우기색(fill) 설정]
# → 화면 전체를 검정으로 칠함 = 그림판 지우기
draw.rectangle((0,0,width,height), outline=0, fill=0) # 0: 검정색, 255: 흰색

while True:
    # 스위치, X, Y 축 포지션에 따른 디지털 전압값을 읽어 옴
    sw_val = readadc(sw_channel)
    vrx_pos = readadc(vrx_channel)
    vry_pos = readadc(vry_channel)

    # 측정값을 모니터 화면에 출력
    print('Switch = {0:0.2f}'.format(sw_val))
    print('X-axis = {0:0.2f}'.format(vrx_pos))
    print('Y-axis = {0:0.2f}'.format(vry_pos))

    # 매번 그림판을 지우고(검정) 새로 그림 → 이전 숫자와 안 겹침
    draw.rectangle((0,0,width,height), outline=0, fill=0)

    draw.text((x,y),   ' Switch = {0:0.2f}'.format(sw_val), font=font, fill=255)
    draw.text((x,y+8), ' X-axis = {0:0.2f}'.format(vrx_pos),font=font, fill=255)
    draw.text((x,y+16),' Y-axis = {0:0.2f}'.format(vry_pos), font=font, fill=255)

    # 갱신된 픽셀들로 구성된 OLED 화면 보여줌 (그림판 → OLED로 전송 → 표시)
    display.image(image)
    display.show()

    # 딜레이 시간 0.5초
    time.sleep(0.5)
````

### 14_oled_text.py {#f-10-sensor-14-oled-text-py}

`~/final/10_sensor/14_oled_text.py`

| 항목 | 내용 |
|---|---|
| **기능** | OLED 에 글자 몇 줄 출력하는 최소 코드 (show 함수로 재사용) |
| **핀** | OLED I2C (SDA=GPIO2, SCL=GPIO3, 주소 0x3C) |
| **키워드** | OLED SSD1306 글자 출력 최소 텍스트 화면 지우기 show 함수 |
| **실행** | ~/final/py 14_oled_text.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: OLED 에 글자 몇 줄 출력하는 최소 코드 (show 함수로 재사용)
# 핀:   OLED I2C (SDA=GPIO2, SCL=GPIO3, 주소 0x3C)
# URL:  -
# 키워드: OLED SSD1306 글자 출력 최소 텍스트 화면 지우기 show 함수
# 실행: ~/final/py 14_oled_text.py   (종료 Ctrl+C)

import time
import adafruit_ssd1306
import busio
from board import SCL, SDA
from PIL import Image, ImageDraw, ImageFont

i2c = busio.I2C(SCL, SDA)                               # I2C 연결
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)   # 128x64 OLED (주소 기본 0x3C)
display.fill(0)                                         # 화면 지우기
display.show()

width = display.width
height = display.height
image = Image.new('1', (width, height))                 # 흑백 그림판
draw = ImageDraw.Draw(image)
font = ImageFont.load_default()


def oled_show(*lines):
    """oled_show("첫 줄", "둘째 줄", ...) → 한 줄 8픽셀씩 아래로 (64픽셀이라 최대 8줄)"""
    draw.rectangle((0, 0, width, height), outline=0, fill=0)    # 그림판 지우기 (검정)
    y = -2                                                      # padding
    for line in lines:
        draw.text((0, y), str(line), font=font, fill=255)       # 흰 글자
        y += 8
    display.image(image)                                        # 그림판 → OLED
    display.show()                                              # 실제 표시


if __name__ == "__main__":
    count = 0
    try:
        while True:
            oled_show("Hello OLED", "count = %d" % count, time.strftime("%H:%M:%S"))
            count += 1
            time.sleep(1)
    except KeyboardInterrupt:
        display.fill(0)
        display.show()
````

## 20_past_exam — 기출: Lec7·Lec10 퀴즈, 중간고사 3문항 {#f-20-past-exam}

### lec07_quiz_distance_led.py {#f-20-past-exam-lec07-quiz-distance-led-py}

`~/final/20_past_exam/lec07_quiz_distance_led.py`

| 항목 | 내용 |
|---|---|
| **기능** | [Lec7 퀴즈] 초음파 거리 &lt; 30cm → 빨간 LED 1Hz 깜빡, 아니면 녹색 LED 1Hz 깜빡 |
| **핀** | TRIG 23  ECHO 24  빨강 LED 20  녹색 LED 21 |
| **키워드** | 퀴즈 초음파 거리 30cm PWM 1Hz 깜빡 빨강 녹색 LED 조건 |
| **실행** | ~/final/py lec07_quiz_distance_led.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: [Lec7 퀴즈] 초음파 거리 < 30cm → 빨간 LED 1Hz 깜빡, 아니면 녹색 LED 1Hz 깜빡
# 핀:   TRIG 23  ECHO 24  빨강 LED 20  녹색 LED 21
# URL:  -
# 키워드: 퀴즈 초음파 거리 30cm PWM 1Hz 깜빡 빨강 녹색 LED 조건
# 실행: ~/final/py lec07_quiz_distance_led.py   (종료 Ctrl+C)
# (원본: ~/07_quiz/*_lec7_quiz.py)

# 필요한 라이브러리를 불러옴
import RPi.GPIO as GPIO
import time

# 불필요한 warning 제거, GPIO핀의 번호 모드 설정
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)

# trigger 핀과 echo 핀의 GPIO 핀 번호 설정
TRIG = 23
ECHO = 24
led_pin_1 = 20      # 빨간색 LED
led_pin_2 = 21      # 녹색 LED
print("Distance measurement in process")

# trigger 핀과 echo 핀을 각각 출력과 입력으로 설정
GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)

GPIO.setup(led_pin_1, GPIO.OUT)
GPIO.setup(led_pin_2, GPIO.OUT)


# trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)
GPIO.output(TRIG, False)
print("Waiting for sensor to settle")
time.sleep(2)
# PWM 인스턴스 p1(빨간색 LED), p2(녹색 LED)를 만들고 주파수는 1Hz(주기 1초)로 설정
p1 = GPIO.PWM(led_pin_1, 1)
p2 = GPIO.PWM(led_pin_2, 1)

# duty cycle을 0으로 설정하여 PWM 시작
p1.start(0)
p2.start(0)


try:
    while True:
        GPIO.output(TRIG, True)            # trigger 핀으로부터 3.3V(1, True) 출력 (초음파 발사)
        time.sleep(0.00001)                # 10us 기다림
        GPIO.output(TRIG, False)           # trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)

        start = time.time()                # echo 루프가 한 번도 실행되지 않을 경우를 대비해 초기화
        stop = time.time()
        while GPIO.input(ECHO) == False:   # echo 핀에 0V(0, False) 입력될 경우
            start = time.time()            # time.time(): 1970년 1월 1일 0시 0분 0초이후 경과한 시간을 초단위로 반환
        while GPIO.input(ECHO) == True:    # echo 핀에 3.3V(1, True) 입력될 경우 (물체에 반사되어 초음파 수신)
            stop = time.time()

        check_time = stop - start              # 초음파가 발사되어 수신될 때까지 걸린 시간
        distance = check_time * 34300 / 2      # 초음파센서와 물체와의 거리 계산
        print("Distance : %.1f cm"%(distance))

        if distance < 30:
            p1.ChangeDutyCycle(50)             # 빨간색 LED: 1초 주기 중 0.5초 켜짐 (깜빡임)
            p2.ChangeDutyCycle(0)              # 녹색 LED 끔
        else:
            p1.ChangeDutyCycle(0)              # 빨간색 LED 끔
            p2.ChangeDutyCycle(50)             # 녹색 LED: 1초 주기 중 0.5초 켜짐 (깜빡임)

        time.sleep(0.4)                        # 0.4초 간격으로 센서 측정
except KeyboardInterrupt:
    print("Measurement stopped by User")
finally:
    p1.stop()
    p2.stop()
    GPIO.cleanup()
````

### lec10_quiz_weather.py {#f-20-past-exam-lec10-quiz-lec10-quiz-weather-py}

`~/final/20_past_exam/lec10_quiz/lec10_quiz_weather.py`

| 항목 | 내용 |
|---|---|
| **기능** | [Lec10 퀴즈] 날씨 API: 버튼 2개(기온/풍속) → fetch('/temp'), fetch('/wind') → #result, 최신 base_time 10분씩 재시도 |
| **URL** | /  /temp  /wind |
| **키워드** | 퀴즈 날씨 기온 풍속 T1H WSD fetch 버튼 base_time 10분 resultCode |
| **실행** | ~/final/py lec10_quiz_weather.py   (종료 Ctrl+C) |
| **메모** | URL: /  /temp  /wind   (Pi 에선 _put_key.sh 가 인증키 채움) |

````python
#-*-coding:utf-8-*-
# 기능: [Lec10 퀴즈] 날씨 API: 버튼 2개(기온/풍속) → fetch('/temp'), fetch('/wind') → #result, 최신 base_time 10분씩 재시도
# 핀:   -
# URL:  /  /temp  /wind
# 키워드: 퀴즈 날씨 기온 풍속 T1H WSD fetch 버튼 base_time 10분 resultCode
# 실행: ~/final/py lec10_quiz_weather.py   (종료 Ctrl+C)
# 메모: URL: /  /temp  /wind   (Pi 에선 _put_key.sh 가 인증키 채움)
# (원본: ~/10_quiz/*_lec10_quiz.py)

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
````

### mid1_joystick_oled.py {#f-20-past-exam-mid1-joystick-oled-py}

`~/final/20_past_exam/mid1_joystick_oled.py`

| 항목 | 내용 |
|---|---|
| **기능** | [중간 1] 조이스틱 값 → OLED 출력 (흰 바탕 검정 글자), SW &lt; 500 이면 Switch = ON |
| **핀** | MCP3008 SW CH0  Y CH1  X CH2 + OLED I2C |
| **키워드** | 중간 조이스틱 OLED 흰 바탕 반전 fill 255 스위치 ON OFF 500 |
| **실행** | ~/final/py mid1_joystick_oled.py   (종료 Ctrl+C) |

````python
#-*-coding:utf-8-*-
# 기능: [중간 1] 조이스틱 값 → OLED 출력 (흰 바탕 검정 글자), SW < 500 이면 Switch = ON
# 핀:   MCP3008 SW CH0  Y CH1  X CH2 + OLED I2C
# URL:  -
# 키워드: 중간 조이스틱 OLED 흰 바탕 반전 fill 255 스위치 ON OFF 500
# 실행: ~/final/py mid1_joystick_oled.py   (종료 Ctrl+C)
# (원본: ~/mid_term/*_mid_exam_prog1.py)

import time
import spidev
import adafruit_ssd1306
from PIL import Image, ImageDraw, ImageFont
from board import SCL, SDA
import busio

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1

    r = spi.xfer2([1, (8+adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

# MCP3008 채널 설정
sw_channel = 0
vrx_channel = 2
vry_channel = 1

spi = spidev.SpiDev()
spi.open(0,0)
spi.max_speed_hz = 100000


# I2C interface 생성
i2c = busio.I2C(SCL, SDA)

# 해상도가 128 X 64 픽셀인 SSD1306 OLED class의 인스턴스 display 생성(addr = 연결된 OLED 주소)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
#display = adafruit_ssd1306.SSD1306_I2C(128, 32, i2c, addr=0x3C)

# OLED 화면 초기화
display.fill(0)
# 갱신된 픽셀들로 구성된 OLED 화면 보여줌
display.show()

# OLED 화면에 출력할 직사각형과 문자열의 left top corner 위치(x,y) 설정
x = 0
padding = -2
y = padding

# OLED 화면에 출력할 문자열의 폰트 설정
font = ImageFont.load_default()

# 주워진 mode('1';흑백화면)과 크기(width,height)를 가지고 이미지 생성
width = display.width
height = display.height
image = Image.new('1', (width, height))

# 이미지 상에 그리기를 수행할 object 생성
draw = ImageDraw.Draw(image)

# 이미지상에 직사각형 그리기[위치와 크기, 윤곽선색(outline), 채우기색(fill) 설정]
# → 화면 전체를 검정으로 칠함 = 그림판 지우기
draw.rectangle((0,0,width,height), outline=0, fill=255) # 0: 검정색, 255: 흰색

while True:
    # 스위치, X, Y 축 포지션에 따른 디지털 전압값을 읽어 옴
    sw_val = readadc(sw_channel)
    vrx_pos = readadc(vrx_channel)
    vry_pos = readadc(vry_channel)
    if sw_val < 500:
        stat = "ON"
    else:
        stat = "OFF"
    # 측정값을 모니터 화면에 출력
    print('Switch = {0:0.2f}'.format(sw_val))
    print('X-axis = {0:0.2f}'.format(vrx_pos))
    print('Y-axis = {0:0.2f}'.format(vry_pos))

    draw.rectangle((0,0,width,height), outline=0, fill=255)
    draw.text((x,y),f"Switch = {stat}", font=font, fill=0)
    draw.text((x,y+8),   ' Switch = {0:0.2f}'.format(sw_val), font=font, fill=0)
    draw.text((x,y+16), ' X-axis = {0:0.2f}'.format(vrx_pos),font=font, fill=0)
    draw.text((x,y+24),' Y-axis = {0:0.2f}'.format(vry_pos), font=font, fill=0)

    # 갱신된 픽셀들로 구성된 OLED 화면 보여줌 (그림판 → OLED로 전송 → 표시)
    display.image(image)
    display.show()

    # 딜레이 시간 0.5초
    time.sleep(0.5)
````

### mid2_button_ldr_led.py {#f-20-past-exam-mid2-button-ldr-led-py}

`~/final/20_past_exam/mid2_button_ldr_led.py`

| 항목 | 내용 |
|---|---|
| **기능** | [중간 2] 버튼으로 측정 on/off 토글 → LDR ≥ 500 이면 빨강 1Hz 깜빡 / 아니면 녹색 1Hz 깜빡 |
| **핀** | 버튼 15  빨강 LED 20  녹색 LED 21  LDR=MCP3008 CH0 |
| **키워드** | 중간 버튼 토글 global LDR 조도 500 PWM 깜빡 빨강 녹색 |
| **실행** | ~/final/py mid2_button_ldr_led.py   (종료 Ctrl+C) |
| **메모** | on_off False 일 때 continue 만 돌아서 CPU 100% → if 안에 time.sleep(0.1) 넣는 게 좋음 |

````python
#-*-coding:utf-8-*-
# 기능: [중간 2] 버튼으로 측정 on/off 토글 → LDR ≥ 500 이면 빨강 1Hz 깜빡 / 아니면 녹색 1Hz 깜빡
# 핀:   버튼 15  빨강 LED 20  녹색 LED 21  LDR=MCP3008 CH0
# URL:  -
# 키워드: 중간 버튼 토글 global LDR 조도 500 PWM 깜빡 빨강 녹색
# 실행: ~/final/py mid2_button_ldr_led.py   (종료 Ctrl+C)
# 메모: on_off False 일 때 continue 만 돌아서 CPU 100% → if 안에 time.sleep(0.1) 넣는 게 좋음
# (원본: ~/mid_term/*_mid_exam_prog2.py)

import spidev
import time
import RPi.GPIO as GPIO

# 딜레이 시간(센서 측정 간격)
delay = 0.5
# MCP3008 채널중 센서에 연결한 채널 설정
ldr_channel = 0
LED = 20
LED2 = 21
button_pin = 15

# boolean 변수 설정 (현재 LED 상태를 기억하는 변수)
on_off = False


GPIO.setmode(GPIO.BCM)

GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW) 
GPIO.setup(LED2, GPIO.OUT, initial=GPIO.LOW) 

# SPI 인스턴스 spi 생성
spi = spidev.SpiDev()
# SPI 통신 시작
spi.open(0,0)
# SPI 통신 속도 설정
spi.max_speed_hz = 100000

p1 = GPIO.PWM(LED, 1)
p2 = GPIO.PWM(LED2, 1)

# duty cycle을 0으로 설정하여 PWM 시작
p1.start(0)
p2.start(0)


def button_callback(channel):
    global on_off    
    print(on_off)
    
    on_off = not on_off        # False <=> True swapping
# MCP3008의 0~7까지 8개의 채널에 입력된 아날로그 전압값을 MCP3008이 디지털값으로 변환하여 SPI 통신을 통해
# MCP3008에서 라즈베리 파이로 읽어옴
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8+adcnum) << 4, 0]) # MCP3008의 adcnum번 채널에 입력된 아날로그 전압값을 MCP3008이 디지털로
                                           # 변환한 값을 SPI 통신을 통해 라즈베리 파이로 읽어옴
    data = ((r[1] & 3) << 8) + r[2]    # data: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값
    return data # r[0]은 무시됨, r[1]의 하위 2비트는 ADC 값의 상위 2비트가 되고 r[2]의 8비트는 ACD 데이터의 하위 8비트가 됨
                # 이 비트들을 합쳐서 총 10비트의 데이터가 최종적으로 MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값이 됨
GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)

while True:
    # readadc 함수로 ldr_channel의 SPI 데이터를 읽어옴
    if on_off == False:
        continue
    ldr_value = readadc(ldr_channel) # ldr_value: MCP3008를 통해 아날로그 전압값을 디지털로 변환한 값 (0~1023)
    print("-----------------------------")
    print("LDR Value: %d"%(ldr_value))

    if ldr_value >= 500:
        p1.ChangeDutyCycle(50)             # 빨간색 LED: 1초 주기 중 0.5초 켜짐 (깜빡임)
        p2.ChangeDutyCycle(0)              # 녹색 LED 끔
    else:
        p1.ChangeDutyCycle(0)              # 빨간색 LED 끔
        p2.ChangeDutyCycle(50)   

    time.sleep(delay) # delay 시간만큼 기다림
````

### mid3_button_distance_oled.py {#f-20-past-exam-mid3-button-distance-oled-py}

`~/final/20_past_exam/mid3_button_distance_oled.py`

| 항목 | 내용 |
|---|---|
| **기능** | [중간 3] 버튼 누를 때마다 초음파 거리 측정 → OLED 에 Distance &lt; 10cm / &gt;= 10cm 표시 |
| **핀** | 버튼 15  TRIG 23  ECHO 24 + OLED I2C |
| **키워드** | 중간 버튼 콜백 초음파 거리 10cm OLED global |
| **실행** | ~/final/py mid3_button_distance_oled.py   (종료 Ctrl+C) |
| **메모** | 콜백 안 while 전에 start = stop = time.time() 넣으면 NameError 안전 |

````python
#-*-coding:utf-8-*-
# 기능: [중간 3] 버튼 누를 때마다 초음파 거리 측정 → OLED 에 Distance < 10cm / >= 10cm 표시
# 핀:   버튼 15  TRIG 23  ECHO 24 + OLED I2C
# URL:  -
# 키워드: 중간 버튼 콜백 초음파 거리 10cm OLED global
# 실행: ~/final/py mid3_button_distance_oled.py   (종료 Ctrl+C)
# 메모: 콜백 안 while 전에 start = stop = time.time() 넣으면 NameError 안전
# (원본: ~/mid_term/*_mid_exam_prog3.py)

import time
import spidev
import adafruit_ssd1306
from PIL import Image, ImageDraw, ImageFont
import RPi.GPIO as GPIO
from board import SCL, SDA
import busio


coment = "Button Not Pushed"
distance = 0

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)



TRIG = 23     # 출력: 초음파 발사 명령
ECHO = 24     # 입력: 초음파가 돌아왔는지 신호
button_pin = 15


GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)
# 버튼
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

def button_callback(channel):
    global coment
    global distance
    GPIO.output(TRIG, True)            # trigger 핀으로부터 3.3V(1, True) 출력 (초음파 발사)
    time.sleep(0.00001)                # 10us 기다림
    GPIO.output(TRIG, False)           # trigger 핀으로부터 0V(0, False) 출력 (즉, 출력하지 않음)

    # ⚠ 아래 while문이 한 번도 안 돌면 start/stop 변수가 안 만들어져 NameError가 날 수 있음
    #   (안전하게 하려면 while문 전에 start = stop = time.time() 으로 초기화)
    while GPIO.input(ECHO) == False:   # echo 핀에 0V(0, False) 입력될 경우
        start = time.time()            # time.time(): 1970년 1월 1일 0시 0분 0초이후 경과한 시간을 초단위로 반환
                                        # → ECHO가 HIGH로 바뀌기 직전까지 계속 갱신 = 발사 시각
    while GPIO.input(ECHO) == True:    # echo 핀에 3.3V(1, True) 입력될 경우 (물체에 반사되어 초음파 수신)
        stop = time.time()             # → ECHO가 LOW로 떨어지기 직전까지 계속 갱신 = 수신 시각

    check_time = stop - start              # 초음파가 발사되어 수신될 때까지 걸린 시간 (왕복)
    distance = check_time * 34000 / 2      # 초음파센서와 물체와의 거리 계산 (cm, 왕복이므로 /2)
    if distance < 10:
        coment = "Distance < 10cm"
    else:
        coment = "Distance >= 10cm"
        
    print("Distance : %.1f cm"%(distance))

GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)
spi = spidev.SpiDev()
spi.open(0,0)
spi.max_speed_hz = 100000


# I2C interface 생성
i2c = busio.I2C(SCL, SDA)

# 해상도가 128 X 64 픽셀인 SSD1306 OLED class의 인스턴스 display 생성(addr = 연결된 OLED 주소)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
#display = adafruit_ssd1306.SSD1306_I2C(128, 32, i2c, addr=0x3C)

# OLED 화면 초기화
display.fill(0)
# 갱신된 픽셀들로 구성된 OLED 화면 보여줌
display.show()

# OLED 화면에 출력할 직사각형과 문자열의 left top corner 위치(x,y) 설정
x = 0
padding = -2
y = padding

# OLED 화면에 출력할 문자열의 폰트 설정
font = ImageFont.load_default()

# 주워진 mode('1';흑백화면)과 크기(width,height)를 가지고 이미지 생성
width = display.width
height = display.height
image = Image.new('1', (width, height))

# 이미지 상에 그리기를 수행할 object 생성
draw = ImageDraw.Draw(image)

# 이미지상에 직사각형 그리기[위치와 크기, 윤곽선색(outline), 채우기색(fill) 설정]
# → 화면 전체를 검정으로 칠함 = 그림판 지우기
draw.rectangle((0,0,width,height), outline=0, fill=255) # 0: 검정색, 255: 흰색


while True:
    draw.rectangle((0,0,width,height), outline=0, fill=255)

    draw.text((x,y),   f"{coment}", font=font, fill=0)
    draw.text((x,y+8), "Distance : %.1f cm"%(distance),font=font, fill=0)

    # 갱신된 픽셀들로 구성된 OLED 화면 보여줌 (그림판 → OLED로 전송 → 표시)
    display.image(image)
    display.show()

    # 딜레이 시간 0.5초
    time.sleep(0.5)
````

#### 20_past_exam 의 templates / static

Flask 파일과 **같은 폴더**에 두어야 `render_template` 이 찾습니다 (`cp -r templates static 답안폴더/`).

**`20_past_exam/lec10_quiz/static/style.css`**

````css
body {
    background-color: antiquewhite;
}

.container {
    width: 700px;
    margin: 0 auto;
    /* 상하여백: 0, 좌우여백: auto */
    text-align: center;
}

.main {
    display: flex;
    /* CSS의새로운레이아웃방식인flexbox 사용*/
}

/* 참고: https://d2.naver.com/helloworld/8540176 */
.main div {
    flex: 1;
}

.main div button {
    background-color: rgb(192, 114, 114);
    width: 150px;
    height: 80px;
    border-radius: 10px;
}
````

**`20_past_exam/lec10_quiz/templates/index.html`**

````html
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
````

## snippets.py — 조각 모음 {#f-snippets-py}

````python
#-*-coding:utf-8-*-
# 기능: 자주 쓰는 함수/블록만 모아 둔 조각 모음 (실행 X, 필요한 부분만 복사)
# 핀:   조각마다 다름
# URL:  -
# 키워드: 조각 snippet 복사 readadc get_distance oled_show 토글 callback PWM Flask fetch MQTT thread base_time
# 실행: 실행하지 말 것. 목록 보기: grep -n "^# ──" ~/final/snippets.py   → sed -n '시작,끝p' snippets.py
raise SystemExit("snippets.py 는 복사용입니다. 실행하지 마세요.")


# ── 1. 공통 시작 (GPIO) ──────────────────────────────────────────────
import RPi.GPIO as GPIO
import time
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
LED = 20
GPIO.setup(LED, GPIO.OUT)
try:
    while True:
        GPIO.output(LED, GPIO.HIGH); time.sleep(0.5)    # 1Hz 깜빡 = 0.5초 ON + 0.5초 OFF
        GPIO.output(LED, GPIO.LOW);  time.sleep(0.5)
except KeyboardInterrupt:
    pass
finally:
    GPIO.cleanup()


# ── 2. 버튼 토글 (callback + global) ─────────────────────────────────
BUTTON = 15
GPIO.setup(BUTTON, GPIO.IN)                 # 외부 pull-down: 안 누름 0, 누름 1
light_on = False
def button_callback(channel):
    global light_on                         # ★ 없으면 UnboundLocalError
    light_on = not light_on
    GPIO.output(LED, light_on)
    print("LED ON!" if light_on else "LED OFF!")
GPIO.add_event_detect(BUTTON, GPIO.RISING, callback=button_callback, bouncetime=300)
# 내부 pull-up 쓰면: GPIO.setup(BUTTON, GPIO.IN, pull_up_down=GPIO.PUD_UP) + GPIO.FALLING


# ── 3. PWM (LED 밝기 / 부저 / 서보) ──────────────────────────────────
p = GPIO.PWM(LED, 50)                       # 핀, 주파수(Hz)
p.start(0)                                  # 듀티비 0%
p.ChangeDutyCycle(50)                       # 밝기 50%   (0~100)
p.ChangeFrequency(262)                      # 부저: 도 262 레 294 미 330 파 349 솔 392 라 440 시 494 도 523
# 서보(50Hz): 0도 ≈ 2.5,  90도 ≈ 7.5,  180도 ≈ 12.5   (duty = 2.5 + angle / 18)
p.stop()


# ── 4. MCP3008 readadc (LDR / 가변저항 / 조이스틱) ───────────────────
import spidev
spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    return ((r[1] & 3) << 8) + r[2]         # 0 ~ 1023
# ldr = readadc(0)   조이스틱(강의 배선): sw = readadc(0); y = readadc(1); x = readadc(2)  (SW 누르면 < 500)


# ── 5. 초음파 get_distance (timeout 포함) ────────────────────────────
TRIG, ECHO = 23, 24
GPIO.setup(TRIG, GPIO.OUT)
GPIO.setup(ECHO, GPIO.IN)
def get_distance():
    GPIO.output(TRIG, False); time.sleep(0.05)
    GPIO.output(TRIG, True);  time.sleep(0.00001)   # 10us 펄스
    GPIO.output(TRIG, False)
    start = stop = time.time()
    t0 = time.time()
    while GPIO.input(ECHO) == 0:
        start = time.time()
        if start - t0 > 0.1:
            return -1                               # 센서 응답 없음
    while GPIO.input(ECHO) == 1:
        stop = time.time()
        if stop - start > 0.1:
            return -1
    return round((stop - start) * 34300 / 2, 1)     # cm  (= 시간 * 17150)


# ── 6. OLED 초기화 + oled_show ───────────────────────────────────────
import adafruit_ssd1306, busio
from board import SCL, SDA
from PIL import Image, ImageDraw, ImageFont
i2c = busio.I2C(SCL, SDA)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
display.fill(0); display.show()
image = Image.new('1', (display.width, display.height))
draw = ImageDraw.Draw(image)
font = ImageFont.load_default()
def oled_show(*lines, invert=False):            # invert=True → 흰 바탕 검정 글자 (중간1)
    bg, fg = (255, 0) if invert else (0, 255)
    draw.rectangle((0, 0, display.width, display.height), outline=0, fill=bg)
    y = -2
    for line in lines:
        draw.text((0, y), str(line), font=font, fill=fg)
        y += 8
    display.image(image); display.show()
# oled_show("Distance:", "%.1f cm" % d)


# ── 7. Flask 뼈대 (고정 / 동적 / 쿼리스트링) ─────────────────────────
from flask import Flask, request, render_template
app = Flask(__name__)

@app.route("/")
def home():
    return render_template("index.html")         # templates/index.html

@app.route("/led/<state>")                       # /led/on
def led(state):
    if state == "on":
        GPIO.output(LED, GPIO.HIGH); return "LED ON"
    elif state == "off":
        GPIO.output(LED, GPIO.LOW);  return "LED OFF"
    return "wrong state"

@app.route("/query")                             # /query?state=on&pin=20
def query():
    state = request.args.get("state")
    pin = request.args.get("pin", type=int)
    if state is None:
        return "state 없음"
    return f"pin={pin}, state={state}"

if __name__ == "__main__":
    try:
        app.run(host="0.0.0.0")                  # 기본 포트 5000, debug=True 쓰면 GPIO 두 번 잡힘 주의
    finally:
        GPIO.cleanup()


# ── 8. HTML 버튼 → fetch → #result  (templates/index.html) ───────────
HTML_FETCH = """
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
  <h1>Control</h1>
  <button onclick="send('/led/on')">LED ON</button>
  <button onclick="send('/led/off')">LED OFF</button>
  <button onclick="send('/distance')">거리</button>
  <div id="result"></div>
  <script>
    function send(path) {
      fetch(path)
        .then(response => response.text())
        .then(data => { document.getElementById("result").innerText = data; });
    }
  </script>
</body>
</html>
"""


# ── 9. MQTT publish (paho) ───────────────────────────────────────────
import paho.mqtt.client as mqtt
client = mqtt.Client()                           # paho 2.x 경고 뜨면: mqtt.Client(mqtt.CallbackAPIVersion.VERSION1)
client.connect("localhost", 1883)
client.publish("inTopic", "1")                   # NodeMCU LED ON
client.disconnect()


# ── 10. MQTT subscribe (paho) ────────────────────────────────────────
def on_connect(client, userdata, flags, rc):
    print("connected rc =", rc)
    client.subscribe("outTopic")                 # 재접속 때도 다시 구독되게 여기서
def on_message(client, userdata, msg):
    text = msg.payload.decode()                  # bytes → str
    print(msg.topic, text)
client = mqtt.Client()
client.on_connect = on_connect
client.on_message = on_message
client.connect("localhost", 1883)
client.loop_forever()                            # 이것만 할 때
# Flask 와 같이 쓸 때: client.loop_start()  →  app.run(host="0.0.0.0")


# ── 11. 기상청 API: 최신 자료 10분씩 재시도 ──────────────────────────
import requests, json
from urllib.parse import unquote
from datetime import datetime, timedelta
url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'
decoded_key = unquote(encoded_key)
def get_latest_items():
    now = datetime.now()
    for minus in range(0, 60, 10):
        base = now - timedelta(minutes=minus)
        params = {'serviceKey': decoded_key, 'pageNo': '1', 'numOfRows': '1000', 'dataType': 'JSON',
                  'base_date': base.strftime("%Y%m%d"), 'base_time': base.strftime("%H%M"),
                  'nx': '63', 'ny': '110'}
        res = requests.get(url, params=params)
        if 200 <= res.status_code < 300:
            d = json.loads(res.text)
            if d['response']['header']['resultCode'] == '00':
                return d["response"]["body"]["items"]["item"]
    return []
# category: T1H 기온, WSD 풍속, REH 습도, RN1 강수량, PTY 강수형태
# for item in get_latest_items():
#     if item["category"] == "T1H": print(item["obsrValue"])


# ── 12. base_date / base_time (정시 기준, 40분 전이면 한 시간 전) ─────
now = datetime.now()
if now.minute < 40:
    now = now - timedelta(hours=1)
base_date = now.strftime("%Y%m%d")
base_time = now.strftime("%H") + "00"


# ── 13. 센서 루프 스레드 + Flask 동시에 ──────────────────────────────
import threading
latest = {"distance": 0}
def sensor_loop():
    while True:
        latest["distance"] = get_distance()       # dict 라 global 필요 없음
        time.sleep(1)
threading.Thread(target=sensor_loop, daemon=True).start()   # daemon=True → Ctrl+C 때 같이 종료
# @app.route("/distance") → return str(latest["distance"])
# app.run(host="0.0.0.0")


# ── 14. 버튼으로 측정 on/off 토글 + 메인 루프 (중간2 형) ─────────────
measuring = False
def toggle(channel):
    global measuring
    measuring = not measuring
GPIO.add_event_detect(BUTTON, GPIO.RISING, callback=toggle, bouncetime=300)
while True:
    if not measuring:
        time.sleep(0.1)                           # ★ sleep 없이 continue 하면 CPU 100%
        continue
    value = readadc(0)
    pin = 21 if value >= 500 else 20
    GPIO.output(pin, 1); time.sleep(0.5)
    GPIO.output(pin, 0); time.sleep(0.5)
````

## 00_INDEX.py — 원문 {#f-00-index-py}

````python
#-*-coding:utf-8-*-
# =====================================================================
#  00_INDEX.py  ─  시험 때 제일 먼저 여는 파일   (cat ~/final/00_INDEX.py | less)
#  실행 파일 아님. 주석만 있음.
# =====================================================================
#
# ── 0. 찾는 법 (터미널만으로) ─────────────────────────────────────────
#   cd ~/final
#   cat 00_INDEX.py | less                  ← 이 파일 (q 로 나가기, /단어 로 검색)
#   head -n 6 */*.py                        ← 모든 파일의 기능/핀/URL/키워드 한눈에
#   head -n 6 07_arduino/*/*.ino            ← 아두이노 전부
#   grep -rl "초음파" .                      ← 단어 들어간 파일 목록
#   grep -rn "add_event_detect" .           ← 단어가 있는 줄 + 줄번호
#   grep -n "^# ──" snippets.py             ← snippets.py 조각 목록
#   sed -n '40,80p' 파일.py                  ← 40~80줄만 보기
#
# ── 1. 실행 / 복사 ──────────────────────────────────────────────────
#   ~/final/py 03_flask_sensor/03_distance_web.py      ← 모든 모듈 다 있는 파이썬 (OLED venv)
#   (같은 것)  ~/OLED/.venv/bin/python 파일.py
#   종료: Ctrl+C       백그라운드: ~/final/py 파일.py &   →  ps -ef | grep py  →  kill PID
#
#   [답안 만들 때는 복사해서 고치기 — 원본은 건드리지 말 것]
#   mkdir -p ~/answer && cd ~/answer
#   cp ~/final/10_sensor/08_ultrasonic.py q1.py
#   cp -r ~/final/03_flask_sensor/templates ~/final/03_flask_sensor/static .   ← HTML 쓰는 Flask 면 폴더째!
#   nano q1.py
#   ⚠ render_template 은 "py 파일 옆의 templates/" 를 찾음 → py 와 templates 를 같은 폴더에
#
# ── 2. 테스트 명령 ──────────────────────────────────────────────────
#   curl localhost:5000/                  curl "localhost:5000/led?state=on"   (? & 있으면 따옴표!)
#   hostname -I                           ← 내 IP (브라우저 / NodeMCU mqtt_server 에 넣기)
#   sudo netstat -tnlp | grep 5000        ← 5000 포트 누가 잡고 있나 (Address already in use 일 때)
#   pkill -f 파일명.py                     ← 이전 실행 죽이기
#   mosquitto_sub -h localhost -t outTopic          ← 구독 (창 하나 따로)
#   mosquitto_sub -t '#' -v                         ← 모든 토픽 + 토픽 이름까지
#   mosquitto_pub -h localhost -t inTopic -m 1      ← 게시
#   sudo systemctl status mosquitto                 ← 브로커 살아있나
#   crontab -e  /  sudo nano /etc/rc.local          ← 자동 실행 (06_process_cron/ 참고)
#   ls /dev/i2c*                                    ← I2C 켜져 있나 (OLED 안 되면 No I2C device at 0x3c = 배선 확인)
#   pinout                                          ← 핀 번호표
#
# ── 3. 문제 키워드 → 파일 ───────────────────────────────────────────
#  [GPIO 기본]
#   LED 깜빡 / 1Hz / n번 반복 ........... 10_sensor/01_led_blink.py  (BOARD 모드: 02_led_blink_board.py)
#   버튼 눌림 확인 (while 폴링) ......... 10_sensor/03_btn_polling.py
#   버튼 누를 때마다 토글 / callback .... 10_sensor/04_btn_callback.py   ★ global 필수
#   LED 밝기 / PWM / 듀티비 ............. 10_sensor/05_pwm_led.py
#   부저 / 음계 / 주파수 ................ 10_sensor/06_pwm_buzzer.py
#   서보 / 각도 ......................... 10_sensor/07_pwm_servo.py
#   초음파 / 거리 / cm .................. 10_sensor/08_ultrasonic.py
#   PIR / 인체 감지 ..................... 10_sensor/09_pir.py
#   가변저항 / MCP3008 / ADC ............ 10_sensor/10_mcp3008_pot.py
#   조도 / LDR / 밝기 센서 .............. 10_sensor/11_ldr.py
#   조이스틱 X Y SW ..................... 10_sensor/12_joystick.py
#   OLED 에 센서 값 ..................... 10_sensor/13_oled_joystick.py
#   OLED 에 글자만 / oled_show 함수 ..... 10_sensor/14_oled_text.py
#
#  [기출 — 조합 문제는 여기부터 보기]
#   거리 < 30cm 빨강 / 아니면 녹색 깜빡 . 20_past_exam/lec07_quiz_distance_led.py
#   조이스틱 → OLED, SW ON .............. 20_past_exam/mid1_joystick_oled.py
#   버튼 토글 + LDR ≥ 500 LED 깜빡 ...... 20_past_exam/mid2_button_ldr_led.py
#   버튼 → 거리 측정 → OLED < 10cm ...... 20_past_exam/mid3_button_distance_oled.py
#   날씨 버튼(기온/풍속) 웹 ............. 20_past_exam/lec10_quiz/   (폴더째 cp -r)
#
#  [Flask 기본]
#   Hello / 라우팅 / <name> ............. 01_flask_basic/01_hello.py
#   /led/on, /led/off 고정 URL .......... 01_flask_basic/02_led_fixed.py
#   /led/<state> 동적 ................... 01_flask_basic/03_led_dynamic.py
#   ?state=on 쿼리스트링 ................ 01_flask_basic/04_led_query.py
#   ?pin=&state= 두 개 .................. 01_flask_basic/05_query_two.py
#
#  [Flask + HTML]
#   버튼 → fetch → 결과 표시 ............ 02_flask_html/01_index_fetch.py  (+ templates/index.html, static/style.css)
#   LED 여러 개 표 / Jinja for .......... 02_flask_html/02_homeLED.py      (+ templates/homeLED.html)
#
#  [Flask + 센서]
#   버튼 상태 웹 ........................ 03_flask_sensor/01_button_web.py
#   PWM 밝기 웹 /pwm/<duty> ............. 03_flask_sensor/02_pwm_web.py
#   거리 웹 /distance ................... 03_flask_sensor/03_distance_web.py
#   ADC(LDR/가변저항) 웹 ................ 03_flask_sensor/04_adc_web.py
#   버튼 여러 개 대시보드 (거리/조도/LED) 03_flask_sensor/05_sensor_dashboard.py  (+ sensor.html)
#   물리 버튼 토글 + 웹 상태 ............ 03_flask_sensor/06_button_toggle_web.py
#   웹 → OLED 글자 / 스레드로 OLED 갱신 . 03_flask_sensor/07_oled_web.py
#
#  [MQTT]  (RPi = 브로커 mosquitto, localhost:1883)
#   웹 /LED/on → NodeMCU LED ............ 04_mqtt/01_flask_mqtt.py   (+ main.html)  ★ 강의 원본
#   구독해서 출력 (sub) ................. 04_mqtt/02_mqtt_sub.py
#   한 번 게시 (pub) .................... 04_mqtt/03_mqtt_pub.py
#   RPi 버튼 → NodeMCU LED .............. 04_mqtt/04_button_to_nodemcu.py
#   NodeMCU 센서값 → RPi 웹 ............. 04_mqtt/05_mqtt_sub_web.py
#   NodeMCU 버튼 → RPi LED .............. 04_mqtt/06_mqtt_sub_led.py
#
#  [아두이노 NodeMCU]  (.ino 는 같은 이름 폴더 안에 있어야 열림)
#   Blink ............................... 07_arduino/01_blink/
#   MQTT 강의 예제 (inTopic/outTopic) ... 07_arduino/02_mqtt_esp8266/   ★ 강의 원본
#   버튼 → LED 토글 ..................... 07_arduino/03_button_led/
#   A0 아날로그 읽기 .................... 07_arduino/04_analog_a0/
#   A0 값 → sensor 토픽 ................. 07_arduino/05_mqtt_a0_publish/     ↔ 04_mqtt/05_mqtt_sub_web.py
#   버튼 → button 토픽 .................. 07_arduino/06_mqtt_button_publish/ ↔ 04_mqtt/06_mqtt_sub_led.py
#   "on"/"off" 문자열로 LED ............. 07_arduino/07_mqtt_led_onoff/
#
#  [API]
#   기상청 기온 한 번 출력 .............. 05_api/01_today_forecast.py
#   base_date / base_time 만들기 ........ 05_api/02_base_time.py
#   기온/풍속/습도 버튼 웹 .............. 05_api/03_weather_buttons.py  (+ weather.html)
#   API 키 ............................. grep -rn "encoded_key" ~/final/05_api   (Pi 에는 이미 채워져 있음)
#
#  [프로세스 / 자동실행]
#   & 백그라운드 / ps / kill ............ 06_process_cron/01_process.py
#   cron / rc.local LED ................. 06_process_cron/02_cron_led.py
#
#  [조각 코드]  함수 하나만 필요할 때 → snippets.py  (grep -n "^# ──" snippets.py)
#
# ── 4. 자주 하는 실수 ───────────────────────────────────────────────
#   callback 안에서 바꾸는 변수 → global 선언 안 하면 UnboundLocalError
#   GPIO.cleanup() 안 하고 끝냄 → 다음 실행 때 경고 (GPIO.setwarnings(False) 로 무시 가능)
#   BCM / BOARD 섞어 씀 → 핀 번호 틀림 (강의는 거의 BCM)
#   초음파 while 루프에 timeout 없음 → 센서 빠지면 무한 대기 (08_ultrasonic 참고)
#   Flask 두 번 실행 → Address already in use → pkill -f 파일명
#   while True 안에 sleep 없이 continue → CPU 100% (mid2 메모 참고)
#   아두이노 delay 는 ms (1초 = 1000),  내장 LED 는 LOW 가 켜짐
#   MQTT 토픽 이름 대소문자 다르면 안 받음 (inTopic ≠ intopic)
# =====================================================================
````

## 실행 도우미

**`~/final/py`**

````sh
#!/bin/sh
# 모든 모듈(flask, paho, requests, RPi.GPIO, spidev, OLED)이 깔린 파이썬으로 실행
# 사용: ~/final/py 파일.py
exec /home/semin/OLED/.venv/bin/python "$@"
````

**`~/final/_put_key.sh`**

````sh
#!/bin/sh
# Pi 에서만 실행: ~/10_quiz 의 API 키를 ~/final 의 placeholder 자리에 채워 넣음
# (PC/GitHub 에는 키가 없고, Pi 에만 키가 들어감)
KEY=$(grep -ho "encoded_key *= *'[^']*'" ~/10_quiz/*.py 2>/dev/null | head -n1 | sed "s/.*'\(.*\)'/\1/")
if [ -z "$KEY" ]; then
  echo "키를 못 찾음: ~/10_quiz/*.py 의 encoded_key 확인"; exit 1
fi
FILES=$(grep -rl --include='*.py' "여기에_일반인증키(Encoding)_붙여넣기" ~/final)
for f in $FILES; do
  sed -i "s|여기에_일반인증키(Encoding)_붙여넣기|$KEY|" "$f"
  echo "키 넣음: $f"
done
````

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

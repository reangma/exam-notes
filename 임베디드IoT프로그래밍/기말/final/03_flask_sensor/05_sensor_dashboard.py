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

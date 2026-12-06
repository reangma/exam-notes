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

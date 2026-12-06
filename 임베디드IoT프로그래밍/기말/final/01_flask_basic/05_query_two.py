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

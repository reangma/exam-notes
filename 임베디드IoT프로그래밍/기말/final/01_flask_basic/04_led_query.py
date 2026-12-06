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

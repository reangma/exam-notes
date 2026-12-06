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

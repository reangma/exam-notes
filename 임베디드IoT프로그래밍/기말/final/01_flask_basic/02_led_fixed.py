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

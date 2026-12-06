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

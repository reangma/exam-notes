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

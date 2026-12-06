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

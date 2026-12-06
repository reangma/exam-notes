#-*-coding:utf-8-*-
# 기능: LED 1초 간격 5번 깜빡 후 종료 (cron / rc.local 에 등록하는 그 코드)
# 핀:   LED 4
# URL:  -
# 키워드: cron crontab 부팅 자동 실행 rc.local daemon LED 5번
# 실행: ~/final/py 02_cron_led.py   (종료 Ctrl+C)
# 메모: crontab -e → * * * * * /home/semin/final/py /home/semin/final/06_process_cron/02_cron_led.py
# (정리 파일의 ex_cron_led 에서 자동 생성)

import RPi.GPIO as GPIO
import time

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

try:
    num = 0
    while (True):
        time.sleep(1)
        GPIO.output(LED, GPIO.HIGH)
        time.sleep(1)
        GPIO.output(LED, GPIO.LOW)
        num = num + 1
        if (num == 5):
            GPIO.cleanup()
            break
except KeyboardInterrupt:
    GPIO.cleanup()

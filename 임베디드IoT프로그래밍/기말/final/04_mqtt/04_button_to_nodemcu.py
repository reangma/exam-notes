#-*-coding:utf-8-*-
# 기능: RPi 버튼 누를 때마다 inTopic 에 '1'/'0' 번갈아 publish → NodeMCU LED 토글
# 핀:   버튼 15 (pull-down)   (NodeMCU 쪽: 07_arduino/02_mqtt_esp8266)
# URL:  -
# 키워드: MQTT 버튼 콜백 publish inTopic NodeMCU LED 토글 global RPi 에서 NodeMCU 제어
# 실행: ~/final/py 04_button_to_nodemcu.py   (종료 Ctrl+C)
# 메모: NodeMCU 없이 확인 → 다른 터미널에서 mosquitto_sub -d -t inTopic

import time
import RPi.GPIO as GPIO
import paho.mqtt.client as mqtt

button_pin = 15
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)

mqttc = mqtt.Client()
mqttc.connect("localhost", 1883, 60)
mqttc.loop_start()                      # 네트워크 처리는 백그라운드

led_on = False


def button_callback(channel):
    global led_on
    led_on = not led_on
    if led_on:
        mqttc.publish("inTopic", "1")   # NodeMCU LED ON
        print("publish inTopic 1")
    else:
        mqttc.publish("inTopic", "0")   # NodeMCU LED OFF
        print("publish inTopic 0")


GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)

try:
    while True:
        time.sleep(0.1)
except KeyboardInterrupt:
    pass
finally:
    mqttc.loop_stop()
    mqttc.disconnect()
    GPIO.cleanup()

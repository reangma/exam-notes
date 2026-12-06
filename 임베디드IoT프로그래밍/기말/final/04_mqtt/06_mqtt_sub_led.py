#-*-coding:utf-8-*-
# 기능: button 토픽 구독 → 메시지 오면 RPi LED 토글 ("on"/"off" 오면 그대로)
# 핀:   LED 20   (NodeMCU 쪽: 07_arduino/06_mqtt_button_publish)
# URL:  -
# 키워드: MQTT subscribe 구독 RPi LED 제어 NodeMCU 버튼 on_message 토글 loop_forever
# 실행: ~/final/py 06_mqtt_sub_led.py   (종료 Ctrl+C)
# 메모: NodeMCU 없이 확인 → mosquitto_pub -t button -m pressed  (또는 -m on / -m off)

import RPi.GPIO as GPIO
import paho.mqtt.client as mqtt

LED = 20
GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

led_on = False


def on_connect(client, userdata, flags, rc):
    print("connected, rc =", rc)
    client.subscribe("button")


def on_message(client, userdata, msg):
    global led_on
    text = msg.payload.decode()
    if text == "on":
        led_on = True
    elif text == "off":
        led_on = False
    else:                               # "pressed" 등 → 토글
        led_on = not led_on
    GPIO.output(LED, led_on)
    print(msg.topic, text, "→ LED", "ON" if led_on else "OFF")


mqttc = mqtt.Client()
mqttc.on_connect = on_connect
mqttc.on_message = on_message
mqttc.connect("localhost", 1883, 60)

try:
    mqttc.loop_forever()                # 여기서 계속 대기하며 메시지 처리
except KeyboardInterrupt:
    pass
finally:
    mqttc.disconnect()
    GPIO.cleanup()

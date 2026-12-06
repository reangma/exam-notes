#-*-coding:utf-8-*-
# 기능: outTopic 구독해서 받은 메시지 출력 (= mosquitto_sub -t outTopic)
# 핀:   -
# URL:  -
# 키워드: MQTT subscribe 구독 on_message on_connect payload decode loop_forever outTopic
# 실행: ~/final/py 02_mqtt_sub.py   (종료 Ctrl+C)
# 메모: 확인: mosquitto_pub -t outTopic -m hi
# (정리 파일의 ex_mqtt_subscribe 에서 자동 생성)

import paho.mqtt.client as mqtt

def on_connect(client, userdata, flags, rc):
    print("connected, rc =", rc)
    client.subscribe("outTopic")

def on_message(client, userdata, msg):
    print(msg.topic, msg.payload.decode())

mqttc = mqtt.Client()
mqttc.on_connect = on_connect
mqttc.on_message = on_message
mqttc.connect('localhost', 1883, 60)
try:
    mqttc.loop_forever()
except KeyboardInterrupt:
    mqttc.disconnect()

// 기능: 2초마다 A0 값을 sensor 토픽에 publish + inTopic 구독('1' ON / '0' OFF) — mqtt_esp8266 변형
// 핀:   센서 → A0,  내장 LED (active LOW)
// 토픽: 게시 sensor / 구독 inTopic       (RPi 쪽: 04_mqtt/05_mqtt_sub_web.py  또는 mosquitto_sub -t sensor)
// 키워드: 아두이노 NodeMCU MQTT publish analogRead A0 센서 값 보내기 String c_str snprintf 2초 millis
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// 바꿀 곳: ssid, password, mqtt_server (RPi IP: hostname -I)

#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";
const char* password = "ad123456789!";
const char* mqtt_server = "192.168.137.76";

WiFiClient espClient;
PubSubClient client(espClient);
unsigned long lastMsg = 0;
char msg[50];

void setup_wifi() {
  delay(10);
  Serial.print("Connecting to ");
  Serial.println(ssid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("");
  Serial.print("WiFi connected, IP: ");
  Serial.println(WiFi.localIP());
}

void callback(char* topic, byte* payload, unsigned int length) {
  Serial.print("Message arrived [");
  Serial.print(topic);
  Serial.print("] ");
  for (int i = 0; i < length; i++) {
    Serial.print((char)payload[i]);
  }
  Serial.println();
  if ((char)payload[0] == '1') {
    digitalWrite(BUILTIN_LED, LOW);    // ON (active LOW)
  } else {
    digitalWrite(BUILTIN_LED, HIGH);   // OFF
  }
}

void reconnect() {
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
      client.subscribe("inTopic");
    } else {
      Serial.print("failed, rc=");
      Serial.print(client.state());
      Serial.println(" try again in 5 seconds");
      delay(5000);
    }
  }
}

void setup() {
  pinMode(BUILTIN_LED, OUTPUT);
  Serial.begin(115200);
  setup_wifi();
  client.setServer(mqtt_server, 1883);
  client.setCallback(callback);
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();

  unsigned long now = millis();
  if (now - lastMsg > 2000) {                  // 2초마다
    lastMsg = now;
    int value = analogRead(A0);                // 0 ~ 1023
    snprintf(msg, 50, "%d", value);            // 숫자 → 문자열  (String(value).c_str() 도 가능)
    Serial.print("Publish sensor: ");
    Serial.println(msg);
    client.publish("sensor", msg);             // sensor 토픽에 게시
  }
}

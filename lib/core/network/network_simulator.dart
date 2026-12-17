class NetworkSimulator {
  bool online = true;
  int generation = 0;
  void toggle() {
    online = !online;
    generation++;
  }
}

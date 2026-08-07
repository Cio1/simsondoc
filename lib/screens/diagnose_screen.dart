import 'package:flutter/material.dart';
import 'package:simsondoc/services/storage_service.dart';

class DiagnoseScreen extends StatefulWidget {
  const DiagnoseScreen({super.key});

  @override
  State<DiagnoseScreen> createState() => _DiagnoseScreenState();
}

class _DiagnoseScreenState extends State<DiagnoseScreen> {
  late _DiagnoseNode _currentNode;
  bool _isLoading = true;
  Map<String, int> _learnedStats = {};

  @override
  void initState() {
    super.initState();
    _loadLearningData();
  }

  Future<void> _loadLearningData() async {
    final stats = await StorageService.loadStats();
    setState(() {
      _learnedStats = stats;
      _currentNode = _buildCompleteDiagnoseTree();
      _isLoading = false;
    });
  }

  void _resetDiagnose() {
    setState(() {
      _currentNode = _buildCompleteDiagnoseTree();
    });
  }

  void _nextNode(_DiagnoseNode? nextNode) {
    if (nextNode != null) {
      setState(() {
        _currentNode = nextNode;
      });
    }
  }

  Future<void> _reportDefect(String area) async {
    await StorageService.saveDefectClick(area);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("App hat gelernt: Problem lag im Bereich '$area'!")),
    );
    _loadLearningData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("🧠 Lernende Fehlersuche")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Icon(
                _currentNode.isSolution ? Icons.check_circle_outline : Icons.help_outline,
                size: 80,
                color: _currentNode.isSolution ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              _currentNode.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: _currentNode.isSolution ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            const SizedBox(height: 40),

            if (_currentNode.isThreeWayChoice) ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () => _nextNode(_currentNode.yesNode),
                child: const Text("NASS", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade800, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () => _nextNode(_currentNode.threeWayNode),
                child: const Text("FEUCHT", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.brown.shade700, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () => _nextNode(_currentNode.noNode),
                child: const Text("TROCKEN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ]
            else if (!_currentNode.isSolution) ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade800, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () => _nextNode(_currentNode.yesNode),
                child: const Text("JA", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade800, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () => _nextNode(_currentNode.noNode),
                child: const Text("NEIN", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],

            if (_currentNode.isSolution && _currentNode.text.contains("Fehler gefunden")) ...[
              const Text(
                "Welcher Bereich war die Ursache? (App lernt daraus)",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(onPressed: () => _reportDefect('zuendung'), child: const Text("⚡ Zündung")),
                  ElevatedButton(onPressed: () => _reportDefect('vergaser'), child: const Text("⛽ Vergaser")),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(onPressed: () => _reportDefect('elektrik'), child: const Text("🔌 Elektrik")),
                  ElevatedButton(onPressed: () => _reportDefect('sprit'), child: const Text("⛽ Benzinhahn")),
                ],
              ),
              const SizedBox(height: 30),
            ],

            if (_currentNode.isSolution) ...[
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                onPressed: _resetDiagnose,
                icon: const Icon(Icons.refresh),
                label: const Text("Fehlersuche neustarten", style: TextStyle(fontSize: 16)),
              ),
            ],
          ],
        ),
      ),
    );
  }
  _DiagnoseNode _buildCompleteDiagnoseTree() {
    final solSteckerTauschen = _DiagnoseNode.solution("Fehler gefunden: Tausche den Kerzenstecker oder die Zündkerze aus.");
    final solZuendschloss = _DiagnoseNode.solution("Fehler gefunden: Das Zündschloss ist defekt (Kurzschluss auf Masse).");
    final solZuendspuleKaputt = _DiagnoseNode.solution("Fehler gefunden: Die Zündspule ist defekt (geht häufiger kaputt). Erneuere sie.");
    final solWeiteresVideo = _DiagnoseNode.solution("Zündspule scheint okay. Der Fehler liegt tiefer im Motor oder der Geber/Unterbrecher ist defekt. Weiter zu anderem Video.");
    final solFehlerGefundenGeneric = _DiagnoseNode.solution("Fehler gefunden! Das Moped sollte jetzt wieder laufen.");
    final solNebenluft = _DiagnoseNode.solution("Verdacht bestätigt: Führe einen Nebenlufttest an allen Dichtungen durch. Ggf. Wellendichtringe (Simmerringe) tauschen.");
    final solKupplungSimmerring = _DiagnoseNode.solution("Verdacht bestätigt: Wellendichtring auf der Kupplungsseite tauschen (Zweitaktöl wird mit verbrannt).");
    final solZuendungPruefen = _DiagnoseNode.solution("Zündung genauer prüfen (Grundplatte verdreht, Unterbrecherabstand falsch oder Steuerteil defekt).");
    final solBenzinhahn = _DiagnoseNode.solution("Fehler gefunden: Benzinhahn reinigen/tauschen und den Tank gründlich spülen (Rost/Dreck blockiert den Fluss). Tankentlüftung im Deckel reinigen.");

    final qZuendungGenauer = _DiagnoseNode.question("Geht die Zündkerze häufiger kaputt?", yes: solZuendspuleKaputt, no: solZuendungPruefen);
    final qErneutFeucht = _DiagnoseNode.question("Erneut kontrollieren, ob die Zündkerze nur feucht ist. Ist sie immer noch feucht?", yes: qZuendungGenauer, no: solFehlerGefundenGeneric);
    final qWellendichtringKupplung = _DiagnoseNode.question("Verdacht: Wellendichtring auf der Kupplungsseite defekt. Tauschen?", yes: solKupplungSimmerring, no: qErneutFeucht);
    final qNebenluftOderKupplung = _DiagnoseNode.question("Sicherstellen, dass überschüssiges Gemisch aus dem Kurbelraum entfernt ist. Besteht der Verdacht auf Falschluft?", yes: solNebenluft, no: qWellendichtringKupplung);
    final qSpringtSieAnVollgas = _DiagnoseNode.question("Springt sie jetzt an?", yes: solFehlerGefundenGeneric, no: qNebenluftOderKupplung);
    final qVollgasStarten = _DiagnoseNode.question("Ohne Kerze mehrfach kicken (20-30 mal). Danach bei geschlossenem Benzinhahn mit Vollgas starten. Springt sie an?", yes: solFehlerGefundenGeneric, no: qSpringtSieAnVollgas);
    final qStartMitNeuerKerze = _DiagnoseNode.question("Mit neuer Kerze versuchen zu starten. Springt das Moped jetzt an?", yes: solFehlerGefundenGeneric, no: qVollgasStarten);

    final qBenzinhahnMenge = _DiagnoseNode.question("Kommen mindestens 200ml/Min Benzin aus dem Benzinhahn gelaufen?", yes: solNebenluft, no: solBenzinhahn);
    final qBenzinfilter = _DiagnoseNode.question("Falls vorhanden: Ist der zusätzliche Benzinfilter im Schlauch verstopft?", yes: _DiagnoseNode.solution("Entferne oder ersetze den Benzinfilter."), no: qBenzinhahnMenge);
    final qSpringtNachReinigungAn = _DiagnoseNode.question("Vergaser reinigen, Schwimmer und Düsen prüfen. Springt das Moped jetzt an?", yes: solFehlerGefundenGeneric, no: qBenzinfilter);

    final qZustandKerze = _DiagnoseNode.threeWay(
      "Stimmt der Zündzeitpunkt und ist der Funke unter Kompression vorhanden? Wenn ja, kicke kurz: Ist die Kerze nass, feucht oder trocken?",
      nassNode: qVollgasStarten,
      feuchtNode: qStartMitNeuerKerze,
      trockenNode: qSpringtNachReinigungAn,
    );

    final qSpuleFunke = _DiagnoseNode.question("Zündspule prüfen (Kabel direkt an Masse halten). Ist hier ein Funke da?", yes: solFehlerGefundenGeneric, no: solWeiteresVideo);
    final qKlemmeAbziehen = _DiagnoseNode.question("Klemme 2 (braun/weiss) am Zündschloss abziehen. Ist der Funke jetzt da?", yes: solZuendschloss, no: qSpuleFunke);
    final qFunkeOhneStecker = _DiagnoseNode.question("Kerzenstecker abschrauben, das blanke Zündkabel 5mm an den Motorblock halten: Ist der Funke jetzt da?", yes: solSteckerTauschen, no: qKlemmeAbziehen);

    final int zuendungSorgen = (_learnedStats['zuendung'] ?? 0) + (_learnedStats['elektrik'] ?? 0);
    final int spritsorgen = (_learnedStats['vergaser'] ?? 0) + (_learnedStats['sprit'] ?? 0);

    if (spritsorgen > zuendungSorgen) {
      return _DiagnoseNode.question(
        "Moped läuft nicht. Da du oft Vergaser-Probleme hattest: Bekommt der Zylinder Kraftstoff? (Ist die Zündkerze nass oder trocken?)",
        yes: qZustandKerze,
        no: qFunkeOhneStecker,
      );
    } else {
      return _DiagnoseNode.question(
        "Moped springt nicht an. Starten wir die Suche: Ist der Zündfunke da?",
        yes: qZustandKerze,
        no: qFunkeOhneStecker,
      );
    }
  }
}

class _DiagnoseNode {
  final String text;
  final _DiagnoseNode? yesNode;
  final _DiagnoseNode? noNode;
  final _DiagnoseNode? threeWayNode; 
  final bool isSolution;
  final bool isThreeWayChoice;

  _DiagnoseNode.question(this.text, {required _DiagnoseNode yes, required _DiagnoseNode no})
      : yesNode = yes,
        noNode = no,
        threeWayNode = null,
        isThreeWayChoice = false,
        isSolution = false;

  _DiagnoseNode.threeWay(this.text, {required _DiagnoseNode nassNode, required _DiagnoseNode feuchtNode, required _DiagnoseNode trockenNode})
      : yesNode = nassNode,      
        noNode = trockenNode,    
        threeWayNode = feuchtNode,
        isThreeWayChoice = true,
        isSolution = false;

  _DiagnoseNode.solution(this.text)
      : yesNode = null,
        noNode = null,
        threeWayNode = null,
        isThreeWayChoice = false,
        isSolution = true;
}

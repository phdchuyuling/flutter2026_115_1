import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const BMICalculator());

class BMICalculator extends StatelessWidget {
  const BMICalculator({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI 計算器',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF177E89),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
      ),
      home: const BMIScreen(),
    );
  }
}

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final heightFocus = FocusNode();
  final weightFocus = FocusNode();

  double? bmi;
  String? error;

  @override
  void dispose() {
    heightController.dispose();
    weightController.dispose();
    heightFocus.dispose();
    weightFocus.dispose();
    super.dispose();
  }

  void calculateBMI() {
    final height = double.tryParse(heightController.text.trim()) ?? 0;
    final weight = double.tryParse(weightController.text.trim()) ?? 0;

    if (height < 50 || height > 250) {
      setState(() {
        error = '請輸入 50 至 250 公分之間的身高';
        bmi = null;
      });
      heightFocus.requestFocus();
      return;
    }

    if (weight < 10 || weight > 300) {
      setState(() {
        error = '請輸入 10 至 300 公斤之間的體重';
        bmi = null;
      });
      weightFocus.requestFocus();
      return;
    }

    setState(() {
      bmi = weight / ((height / 100) * (height / 100));
      error = null;
    });
    weightFocus.unfocus();
  }

  void reset() {
    heightController.clear();
    weightController.clear();
    setState(() {
      bmi = null;
      error = null;
    });
    heightFocus.requestFocus();
  }

  ({String label, String note, Color color}) bmiInfo(double value) {
    if (value < 18.5) {
      return (
        label: '體重過輕',
        note: '建議確認飲食與睡眠，並諮詢專業人員。',
        color: const Color(0xFF3973B5),
      );
    }
    if (value < 24) {
      return (
        label: '體重適中',
        note: '目前落在成人一般建議範圍內。',
        color: const Color(0xFF177E89),
      );
    }
    if (value < 27) {
      return (
        label: '體重過重',
        note: '可透過規律活動與均衡飲食調整。',
        color: const Color(0xFFD18B24),
      );
    }
    return (
      label: '肥胖範圍',
      note: '建議與醫療或營養專業人員討論健康計畫。',
      color: const Color(0xFFC74B50),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 32 : 18,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Color(0xFF177E89),
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        child: const Icon(Icons.monitor_heart_outlined,
                            color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '健康檢視',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF58706D),
                            ),
                          ),
                          Text(
                            'BMI 計算器',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF163A3D),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _buildInputPanel()),
                        const SizedBox(width: 20),
                        Expanded(flex: 5, child: _buildResultPanel()),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildInputPanel(),
                        const SizedBox(height: 16),
                        _buildResultPanel(),
                      ],
                    ),
                  const SizedBox(height: 18),
                  const Text(
                    'BMI僅供健康參考，不能取代醫療專業判斷。',
                    style: TextStyle(fontSize: 12, color: Color(0xFF71817F)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE1E7E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '輸入基本資料',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF163A3D),
            ),
          ),
          const SizedBox(height: 20),
          _buildNumberField(
            controller: heightController,
            focusNode: heightFocus,
            label: '身高',
            unit: '公分',
            hint: '例如 170',
            icon: Icons.height,
          ),
          const SizedBox(height: 16),
          _buildNumberField(
            controller: weightController,
            focusNode: weightFocus,
            label: '體重',
            unit: '公斤',
            hint: '例如 65',
            icon: Icons.monitor_weight_outlined,
            onSubmitted: (_) => calculateBMI(),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.error_outline, size: 18, color: Color(0xFFC74B50)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(error!,
                      style: const TextStyle(color: Color(0xFFC74B50))),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: calculateBMI,
                  icon: const Icon(Icons.calculate_outlined, size: 20),
                  label: const Text('開始計算'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              if (bmi != null || heightController.text.isNotEmpty || weightController.text.isNotEmpty) ...[
                const SizedBox(width: 10),
                IconButton.outlined(
                  onPressed: reset,
                  tooltip: '清除資料',
                  icon: const Icon(Icons.refresh),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(52, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String unit,
    required String hint,
    required IconData icon,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction:
          onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      onSubmitted: onSubmitted,
      onChanged: (_) {
        if (error != null) setState(() => error = null);
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixText: unit,
        filled: true,
        fillColor: const Color(0xFFF8FAF9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFDDE5E2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFDDE5E2)),
        ),
      ),
    );
  }

  Widget _buildResultPanel() {
    final hasResult = bmi != null;

    if (!hasResult) {
      return Container(
        height: 360,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF163A3D),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.insights_outlined, size: 32, color: Color(0xFF7FD0C8)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '準備開始',
                  style: TextStyle(
                    fontSize: 24,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '輸入身高與體重，立即查看目前的 BMI 結果與分類。',
                  style: TextStyle(fontSize: 15, color: Color(0xFFD7E6E3)),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final info = bmiInfo(bmi!);
    final height = double.tryParse(heightController.text.trim()) ?? 0;
    final low = 18.5 * (height / 100) * (height / 100);
    final high = 23.9 * (height / 100) * (height / 100);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: info.color.withValues(alpha: 0.35), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '分析結果',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF163A3D),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: info.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  info.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: info.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: 150,
              height: 150,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: info.color.withValues(alpha: 0.08),
                border: Border.all(color: info.color, width: 8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    bmi!.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 38,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      color: info.color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text('BMI',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(info.note,
              style: const TextStyle(fontSize: 14, color: Color(0xFF4E625F))),
          const SizedBox(height: 18),
          const Divider(height: 1, color: Color(0xFFE2E8E6)),
          const SizedBox(height: 16),
          const Text('此身高的建議體重範圍',
              style: TextStyle(fontSize: 13, color: Color(0xFF71817F))),
          const SizedBox(height: 4),
          Text('${low.toStringAsFixed(1)}–${high.toStringAsFixed(1)} kg',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF163A3D),
              )),
        ],
      ),
    );
  }
}

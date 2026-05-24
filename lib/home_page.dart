import 'dart:ui';

import 'package:flutter/material.dart';

import 'gemini_service.dart';
import 'weather_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController cityController = TextEditingController();

  String? cityName;
  double? temperature;
  String? condition;
  String? humidity;
  String? windSpeed;
  String advice = '';

  bool isLoading = false;
  bool isAdviceLoading = false;

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  Future<void> fetchWeather() async {
    final query = cityController.text.trim();
    if (query.isEmpty) {
      _showMessage('Enter a city name first.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      isLoading = true;
      isAdviceLoading = false;
      advice = '';
    });

    try {
      final data = await WeatherService.getWeather(query);

      final current = data['current'] as Map<String, dynamic>;
      final location = data['location'] as Map<String, dynamic>;
      final city = location['name'] as String? ?? query;
      final temp = (current['temp_c'] as num?)?.toDouble() ?? 0;
      final weatherCondition =
          (current['condition'] as Map<String, dynamic>)['text'] as String? ??
              'Unknown';
      final hum = current['humidity'].toString();
      final wind = current['wind_kph'].toString();

      if (!mounted) {
        return;
      }

      setState(() {
        cityName = city;
        temperature = temp;
        condition = weatherCondition;
        humidity = '$hum %';
        windSpeed = '$wind kph';
        isLoading = false;
        isAdviceLoading = true;
      });

      final aiAdvice = await GeminiService.getWeatherAdvice(
        weatherCondition,
        temp,
        city,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        advice = aiAdvice;
        isAdviceLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        isAdviceLoading = false;
      });

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  IconData _resolveWeatherIcon(String? text) {
    final value = (text ?? '').toLowerCase();

    if (value.contains('sun') || value.contains('clear')) {
      return Icons.wb_sunny_rounded;
    }
    if (value.contains('rain') || value.contains('drizzle')) {
      return Icons.umbrella_rounded;
    }
    if (value.contains('storm') || value.contains('thunder')) {
      return Icons.flash_on_rounded;
    }
    if (value.contains('snow') || value.contains('ice')) {
      return Icons.ac_unit_rounded;
    }

    return Icons.cloud_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasWeather = cityName != null && condition != null && temperature != null;

    return Scaffold(
      body: Stack(
        children: [
          const _AuroraBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Aurora Weather',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF16325C),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Live weather, wrapped in a soft glass dashboard with quick AI advice.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF48617F),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                _GlassPanel(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Search a city',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF183252),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: cityController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => fetchWeather(),
                        decoration: InputDecoration(
                          hintText: 'Try Karachi, Tokyo, or Oslo',
                          prefixIcon: const Icon(Icons.location_searching_rounded),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.38),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: isLoading ? null : fetchWeather,
                          icon: const Icon(Icons.auto_awesome_rounded),
                          label: const Text('Check the sky'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: const Color(0xFF314EF8),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (isLoading)
                  const _GlassPanel(
                    padding: EdgeInsets.all(18),
                    child: Column(
                      children: [
                        LinearProgressIndicator(
                          minHeight: 10,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                        ),
                        SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Pulling the latest weather...'),
                        ),
                      ],
                    ),
                  ),
                if (!isLoading && !hasWeather)
                  _GlassPanel(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What this version emphasizes',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF183252),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const _FeatureRow(
                          icon: Icons.blur_on_rounded,
                          title: 'Frosted glass',
                          description: 'Translucent panels and layered gradients keep the interface airy.',
                        ),
                        const SizedBox(height: 10),
                        const _FeatureRow(
                          icon: Icons.bar_chart_rounded,
                          title: 'Focused metrics',
                          description: 'The most useful weather details are surfaced without clutter.',
                        ),
                        const SizedBox(height: 10),
                        const _FeatureRow(
                          icon: Icons.psychology_alt_rounded,
                          title: 'Quick AI advice',
                          description: 'Gemini adds a short practical note after the core weather loads.',
                        ),
                      ],
                    ),
                  ),
                if (hasWeather) ...[
                  _GlassPanel(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cityName!,
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF102849),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.42),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      condition!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF284867),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.36),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Icon(
                                _resolveWeatherIcon(condition),
                                size: 38,
                                color: const Color(0xFF274DDB),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Text(
                          '${temperature!.round()}°C',
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: const Color(0xFF142C55),
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: _MetricCard(
                                icon: Icons.water_drop_rounded,
                                label: 'Humidity',
                                value: humidity!,
                                accent: const Color(0xFF3C8DFF),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _MetricCard(
                                icon: Icons.air_rounded,
                                label: 'Wind',
                                value: windSpeed!,
                                accent: const Color(0xFF7D53F6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _GlassPanel(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              color: Color(0xFF5A42F4),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Aurora AI advice',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF183252),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (isAdviceLoading)
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LinearProgressIndicator(
                                minHeight: 8,
                                borderRadius: BorderRadius.all(Radius.circular(999)),
                              ),
                              SizedBox(height: 12),
                              Text('Gemini is drafting a quick recommendation...'),
                            ],
                          )
                        else
                          Text(
                            advice,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: const Color(0xFF304C69),
                              height: 1.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuroraBackground extends StatelessWidget {
  const _AuroraBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFF6FBFF),
            Color(0xFFE7ECFF),
            Color(0xFFF7EEFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          _Orb(
            top: -80,
            right: -20,
            size: 220,
            color: const Color(0x805B8CFF),
          ),
          _Orb(
            top: 220,
            left: -60,
            size: 180,
            color: const Color(0x808A63FF),
          ),
          _Orb(
            bottom: -40,
            right: 10,
            size: 190,
            color: const Color(0x80A7E7FF),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({
    this.top,
    this.right,
    this.bottom,
    this.left,
    required this.size,
    required this.color,
  });

  final double? top;
  final double? right;
  final double? bottom;
  final double? left;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 70,
              spreadRadius: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    required this.padding,
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.42),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140A1A33),
                blurRadius: 30,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent),
          const SizedBox(height: 14),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF47607E),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF183252),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: const Color(0xFF3D63FA)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF183252),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  color: Color(0xFF47607E),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import 'weather_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final WeatherService _service = WeatherService();
  bool _isLoading = false;
  final List<String> _recentCities = [];

  Future<void> _search(String city) async {
    if (city.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        _service.fetchWeather(city.trim()),
        _service.fetchForecast(city.trim()),
      ]);

      if (!mounted) return;

      final weather = results[0] as Weather;
      final forecast = results[1] as ForecastModel;

      setState(() {
        _recentCities.remove(city.trim());
        _recentCities.insert(0, city.trim());
        if (_recentCities.length > 5) _recentCities.removeLast();
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WeatherScreen(
            weather: weather,
            forecast: forecast,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4A90D9), Color(0xFF7BB8F0)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        _buildSearchBar(),
                        const SizedBox(height: 12),
                        if (_recentCities.isNotEmpty) _buildChips(),
                        const SizedBox(height: 12),
                        _buildSearchButton(),
                        const SizedBox(height: 60),
                        _buildIllustration(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          const Text('✦', style: TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(width: 8),
          const Text(
            'Application Météo',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          if (_recentCities.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh_rounded,
                  color: Colors.white, size: 20),
              onPressed: () {
                setState(() {
                  _controller.clear();
                  _recentCities.clear();
                });
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.4), width: 0.8),
      ),
      child: TextField(
        controller: _controller,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        onSubmitted: _search,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Entrez le nom d\'une ville...',
          hintStyle:
          TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 15),
          prefixIcon:
          Icon(Icons.search_rounded, color: Colors.white.withOpacity(0.7)),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (_, value, __) => value.text.isNotEmpty
                ? IconButton(
              icon: Icon(Icons.clear_rounded,
                  color: Colors.white.withOpacity(0.7), size: 18),
              onPressed: () => setState(() => _controller.clear()),
            )
                : const SizedBox.shrink(),
          ),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildChips() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _recentCities.map((city) {
          return GestureDetector(
            onTap: () {
              _controller.text = city;
              _search(city);
            },
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Colors.white.withOpacity(0.4), width: 0.8),
              ),
              child: Text(
                city,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : () => _search(_controller.text),
        icon: _isLoading
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
              color: Colors.white, strokeWidth: 2),
        )
            : const Icon(Icons.search_rounded, size: 18),
        label: const Text('Obtenir la météo',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.3),
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: BorderSide(color: Colors.white.withOpacity(0.4), width: 0.8),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text('🌍', style: TextStyle(fontSize: 50)),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Recherchez une ville',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'pour obtenir la météo en temps réel',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
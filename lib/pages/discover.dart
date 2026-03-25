import 'package:flutter/material.dart';
import 'package:metro/pages/real_time_map_page.dart';
import 'package:metro/theme/app_colors.dart';
import 'package:metro/models/station_data.dart';
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Metro Algiers',
      theme: ThemeData(
        fontFamily: 'Segoe UI',
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: AppColors.primary,
      ),
      home: const SchedulesPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SchedulesPage extends StatelessWidget {
  const SchedulesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF1e3c72), Color(0xFF2a5298)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 8 : 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(isMobile ? 12 : 20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(isMobile ? 12 : 20),
                child: Column(
                  children: [
                    const _Header(),
                    // Map section - takes up 60% of available space
                    Expanded(
                      flex: 1,
                      child: const MetroMapImage(),
                    ),
                    // Discovery section - takes up 40% of available space
                    Expanded(
                      flex: 2,
                      child: const DiscoverySection(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Container(

      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF51A3EC), Color(0xFF0E2A47)],
        ),
        // Add shadow to make it appear above other elements
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),

      child: Material(
        elevation: 1,
        color: Colors.transparent,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 11 : 28, vertical: isMobile ? 10 : 16,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF51A3EC), Color(0xFF0E2A47)],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: isMobile ? 60 : 70,
                height: isMobile ? 80 : 70,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Center(
                  child: Image.asset(
                    'assets/logoMetro.png',
                    height: isMobile ? 24 : 40,
                  ),

                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Metro Algiers',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w300),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class Station {
  final String id;
  final String name;
  final String description;
  final String nearbyAttractions;
  final double fx;
  final double fy;
  final String address;
  const Station(this.id, this.name, this.description, this.nearbyAttractions, this.fx, this.fy,this.address);
}


const double _imgW = 918.0;
const double _imgH = 551.0;
const double _imgAspect = _imgW / _imgH;






class MetroMapImage extends StatelessWidget {
  const MetroMapImage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
      ),
      child: InteractiveViewer(
        minScale: 0.7,
        maxScale: 4,
        boundaryMargin: const EdgeInsets.all(120),
        clipBehavior: Clip.hardEdge,
        child: Center(
          child: AspectRatio(
            aspectRatio: _imgAspect,
            child: Container(

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/algiers_line1.png', //we use a photo for now
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}



class DiscoverySection extends StatelessWidget {
  const DiscoverySection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
        border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Column(
        children: [
          // Section header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 24,
              vertical: isMobile ? 12 : 16,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF51A3EC), Color(0xFF0E2A47)],
              ),
            ),
            child: Text(
              'Discover stations',
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 18 : 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Station list
          Expanded(
            child: _StationList(
              stations_info: StationData.stations_info,
              isMobile: isMobile,
            ),
          ),
        ],
      ),
    );
  }
}

class _StationList extends StatelessWidget {
  final List<Station> stations_info;
  final bool isMobile;

  const _StationList({
    required this.stations_info,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.all(isMobile ? 8 : 12),
      itemCount: stations_info.length,
      itemBuilder: (context, index) {
        final station = stations_info[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE0E0E0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            dense: isMobile,
            contentPadding: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 16,
              vertical: isMobile ? 4 : 8,
            ),
            leading: Container(
              width: isMobile ? 32 : 36,
              height: isMobile ? 32 : 36,
              decoration: const BoxDecoration(
                color: Color(0xFF2E77BD),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.train,
                color: Colors.white,
                size: 18,
              ),
            ),
            title: Text(
              station.name,
              style: TextStyle(
                fontSize: isMobile ? 14 : 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2c3e50),
              ),
            ),
            subtitle: Text(
              'Tap to discover more',
              style: TextStyle(
                fontSize: isMobile ? 11 : 12,
                color: Colors.grey[600],
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Color(0xFF667eea),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StationDetailPage(station: station),
                ),
              );
            },
          ),
        );
      },
    );
  }
}



class StationDetailPage extends StatelessWidget {
  final Station station;

  const StationDetailPage({super.key, required this.station});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1e3c72), Color(0xFF2a5298)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: isMobile ? 12 : 16,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF51A3EC), Color(0xFF0E2A47)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: isMobile ? 80 : 70,
                      height: isMobile ? 80 : 70,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Center(

                          child: Image.asset(
                            'assets/logoMetro.png',
                            height: isMobile ? 24 : 40,
                          ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        station.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Container(
                  margin: EdgeInsets.all(isMobile ? 8 : 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 20),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(isMobile ? 20 : 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Station header
                          Row(
                            children: [
                              Container(
                                width: isMobile ? 60 : 80,
                                height: isMobile ? 60 : 80,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF51A3EC), Color(0xFF0E2A47)],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.location_on,
                                  color: Colors.white,
                                  size: isMobile ? 30 : 40,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      station.name,
                                      style: TextStyle(
                                        fontSize: isMobile ? 24 : 32,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF2c3e50),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color:  AppColors.secondarylight.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: AppColors.secondarylight.withOpacity(0.3),
                                        ),
                                      ),
                                      child: Text(
                                        'Metro Station',
                                        style: TextStyle(
                                          fontSize: isMobile ? 12 : 14,
                                          color: AppColors.secondarylight,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),

                          // About section
                          _buildInfoCard(
                            context,
                            'About This Station',
                            station.description,
                            Icons.info_outline,
                            isMobile,
                          ),

                          const SizedBox(height: 20),

                          _buildInfoCard(
                            context,
                            'Nearby Attractions',
                            station.nearbyAttractions,
                            Icons.place,
                            isMobile,
                          ),

                          const SizedBox(height: 32),


                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {

                                final mapUtils = MapsDeepLink();
                                // Call the method
                                try {
                                await mapUtils.openDirectionsToAddress(station.address);
                                } catch (e) {
                                print('Error: $e');
                                }

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(

                                    content: Text('Getting directions to ${station.name}...'),
                                    backgroundColor: AppColors.secondarylight,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.secondarylight,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: isMobile ? 16 : 20),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.directions),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Get Directions',
                                    style: TextStyle(
                                      fontSize: isMobile ? 16 : 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, String title, String content, IconData icon, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.secondarylight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: isMobile ? 16 : 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkgrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              color: AppColors.grey,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
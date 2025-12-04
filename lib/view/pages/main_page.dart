part of 'pages.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // 1. Controls which tab is active. 0 is the default (Home/Domestic).
  int _selectedIndex = 0;

  // 2. The list of pages to show
  final List<Widget> _pages = [
    const HomePage(),          // Index 0: Domestic (Default)
    const InternationalPage(), // Index 1: International
    const HelloPage(),         // Index 2: Hello
  ];

  // 3. Function to update the state when a tab is clicked
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The body swaps out based on the index
      body: _pages[_selectedIndex],
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blue[800],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed, // Keeps buttons stable
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'Domestic',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.public),
            label: 'International',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.waving_hand),
            label: 'Hello',
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';

void main() => runApp(SubhaniCafeApp());

// GLOBAL STATES
List<Map<String, dynamic>> globalCart = [];
List<Map<String, dynamic>> globalOrders = [];
List<Map<String, dynamic>> globalFavorites = [];

class SubhaniCafeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Subhani Cafe',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange, primary: Colors.orange[900]),
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: SplashScreen(),
    );
  }
}

// --- 1. SPLASH SCREEN ---
class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 3), () =>
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => OnboardingScreen())));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[900],
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.coffee, size: 100, color: Colors.white),
        SizedBox(height: 10),
        Text("SUBHANI CAFE", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
      ])),
    );
  }
}

// --- 2. ONBOARDING SCREEN ---
class OnboardingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(children: [
        _buildStep("Fresh Coffee", "Roasted beans delivered to you.", Icons.eco),
        _buildStep("Fast Delivery", "Hot coffee at your door.", Icons.speed),
        _buildStep("Rewards", "Earn points for every cup.", Icons.card_giftcard),
        Center(child: ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => LoginScreen())), child: Text("Get Started"))),
      ]),
    );
  }
  Widget _buildStep(String t, String s, IconData icon) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(icon, size: 100, color: Colors.orange[900]),
    Text(t, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    Text(s)
  ]);
}

// --- 3. LOGIN SCREEN ---
class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(padding: EdgeInsets.all(20), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text("Login", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
        TextField(decoration: InputDecoration(labelText: "Email")),
        TextField(decoration: InputDecoration(labelText: "Password"), obscureText: true),
        SizedBox(height: 20),
        ElevatedButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => HomePage())), child: Text("Login")),
        TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => RegisterScreen())), child: Text("Create Account"))
      ])),
    );
  }
}

// --- 4. REGISTER SCREEN ---
class RegisterScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text("Sign Up")),
        body: Padding(padding: EdgeInsets.all(20), child: Column(children: [
          TextField(decoration: InputDecoration(labelText: "Full Name")),
          TextField(decoration: InputDecoration(labelText: "Email")),
          TextField(decoration: InputDecoration(labelText: "Password")),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: Text("Register"))
        ]))
    );
  }
}

// --- 5. HOME PAGE ---
class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Map<String, dynamic>> menu = [
    {'name': 'Espresso', 'price': 1350, 'img': 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?w=400'},
    {'name': 'Caramel Latte', 'price': 1500, 'img': 'https://images.unsplash.com/photo-1561047029-3000c68339ca?w=400'},
    {'name': 'Mocha Blast', 'price': 1700, 'img': 'https://images.unsplash.com/photo-1559496417-e7f25cb247f3?w=400'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Subhani Cafe"), actions: [
        IconButton(icon: Icon(Icons.shopping_cart), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CartScreen())).then((_) => setState(() {})))
      ]),
      drawer: AppDrawer(),
      body: GridView.builder(
        padding: EdgeInsets.all(10),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.8),
        itemCount: menu.length,
        itemBuilder: (context, i) => Card(child: Column(children: [
          Expanded(child: Image.network(menu[i]['img'], fit: BoxFit.cover, width: double.infinity)),
          Text(menu[i]['name'], style: TextStyle(fontWeight: FontWeight.bold)),
          Text("${menu[i]['price']} PKR"),
          TextButton(onPressed: () {
            setState(() => globalCart.add(menu[i]));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Added!")));
          }, child: Text("ADD TO CART"))
        ])),
      ),
    );
  }
}

// --- 6. CART SCREEN ---
class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    int total = globalCart.fold(0, (sum, item) => sum + (item['price'] as int));
    return Scaffold(
      appBar: AppBar(title: Text("Cart")),
      body: globalCart.isEmpty ? Center(child: Text("Empty Cart")) : Column(children: [
        Expanded(child: ListView.builder(itemCount: globalCart.length, itemBuilder: (c, i) => ListTile(
          title: Text(globalCart[i]['name']),
          trailing: IconButton(icon: Icon(Icons.delete), onPressed: () => setState(() => globalCart.removeAt(i))),
        ))),
        Padding(padding: EdgeInsets.all(20), child: Text("Total: $total PKR", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => PaymentMethodScreen())), child: Text("Checkout"))
      ]),
    );
  }
}

// --- 7. ORDER HISTORY ---
class OrderHistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text("My Orders")),
        body: globalOrders.isEmpty ? Center(child: Text("No Orders Yet")) : ListView.builder(
            itemCount: globalOrders.length,
            itemBuilder: (c, i) => Card(child: ListTile(title: Text("Order #${globalOrders[i]['id']}"), subtitle: Text("Total: ${globalOrders[i]['total']} PKR")))
        )
    );
  }
}

// --- 8. PROFILE SCREEN ---
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Profile")), body: Column(children: [
      SizedBox(height: 20),
      Center(child: CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50))),
      ListTile(title: Text("Name"), subtitle: Text("Abdullah Subhani")),
      ListTile(title: Text("Email"), subtitle: Text("subhani@cafe.com")),
    ]));
  }
}

// --- 9. TABLE RESERVATION ---
class TableReservationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Table Booking")), body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.restaurant, size: 80),
      ElevatedButton(onPressed: (){}, child: Text("Book for 2 People"))
    ])));
  }
}

// --- 10. REWARDS SCREEN ---
class RewardsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Rewards")), body: Center(child: Text("Points Earned: 450", style: TextStyle(fontSize: 24))));
  }
}

// --- 11. FAVORITES SCREEN ---
class FavoritesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Favorites")), body: Center(child: Text("You haven't liked anything yet.")));
  }
}

// --- 12. TRACK ORDER SCREEN ---
class TrackOrderScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Tracking")), body: Center(child: Column(children: [
      Icon(Icons.delivery_dining, size: 100),
      Text("Your order is on the way!")
    ])));
  }
}

// --- 13. SETTINGS SCREEN ---
class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Settings")), body: ListView(children: [
      SwitchListTile(title: Text("Notifications"), value: true, onChanged: (v){}),
      ListTile(title: Text("Language"), subtitle: Text("English")),
    ]));
  }
}

// --- 14. ABOUT US SCREEN ---
class AboutUsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("About")), body: Padding(padding: EdgeInsets.all(20), child: Text("Subhani Cafe serves the best coffee in town.")));
  }
}

// --- 15. CONTACT SUPPORT SCREEN ---
class ContactSupportScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Support")), body: Center(child: Text("Email: help@subhanicafe.com")));
  }
}

// --- 16. FEEDBACK SCREEN ---
class FeedbackScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Feedback")), body: Column(children: [
      TextField(decoration: InputDecoration(hintText: "Your feedback")),
      ElevatedButton(onPressed: (){}, child: Text("Submit"))
    ]));
  }
}

// --- 17. GALLERY SCREEN ---
class GalleryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Gallery")), body: GridView.count(crossAxisCount: 2, children: [
      Image.network("https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=300", fit: BoxFit.cover),
      Image.network("https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=300", fit: BoxFit.cover)
    ]));
  }
}

// --- 18. PRIVACY POLICY SCREEN ---
class PrivacyPolicyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Privacy")), body: Padding(padding: EdgeInsets.all(20), child: Text("We value your privacy.")));
  }
}

// --- 19. BEAN STORE SCREEN ---
class BeanStoreScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Bean Store")), body: ListTile(title: Text("Arabica Dark Roast"), subtitle: Text("1500 PKR")));
  }
}

// --- 20. PAYMENT METHOD SCREEN ---
class PaymentMethodScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Payment")),
      body: Center(child: ElevatedButton(onPressed: () {
        int total = globalCart.fold(0, (sum, item) => sum + (item['price'] as int));
        globalOrders.add({'id': 1000 + globalOrders.length, 'total': total, 'date': 'Today'});
        globalCart.clear();
        showDialog(context: context, builder: (c) => AlertDialog(title: Text("Done"), content: Text("Order Placed!"), actions: [
          TextButton(onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => HomePage()), (r) => false), child: Text("OK"))
        ]));
      }, child: Text("Pay Cash on Delivery"))),
    );
  }
}

// --- 21. LOGOUT SCREEN ---
class LogoutScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Logout")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, size: 80, color: Colors.orange[900]),
            SizedBox(height: 20),
            Text("Are you sure you want to exit?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Cancel")
                ),
                SizedBox(width: 20),
                ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[900], foregroundColor: Colors.white),
                    onPressed: () {
                      // Navigate back to Login and remove all other screens from the stack
                      Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (c) => LoginScreen()),
                              (route) => false
                      );
                    },
                    child: Text("Logout")
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// --- SHARED DRAWER ---
class AppDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(children: [
        DrawerHeader(child: Center(child: Text("SUBHANI CAFE", style: TextStyle(color: Colors.white, fontSize: 24))), decoration: BoxDecoration(color: Colors.orange[900])),
        _tile(context, "Home", Icons.home, HomePage()),
        _tile(context, "Profile", Icons.person, ProfileScreen()),
        _tile(context, "Orders", Icons.history, OrderHistoryScreen()),
        _tile(context, "Tracking", Icons.map, TrackOrderScreen()),
        _tile(context, "Rewards", Icons.star, RewardsScreen()),
        _tile(context, "Reservations", Icons.table_bar, TableReservationScreen()),
        _tile(context, "Favorites", Icons.favorite, FavoritesScreen()),
        _tile(context, "Bean Store", Icons.shopping_bag, BeanStoreScreen()),
        _tile(context, "Gallery", Icons.image, GalleryScreen()),
        _tile(context, "Feedback", Icons.feedback, FeedbackScreen()),
        _tile(context, "Support", Icons.help, ContactSupportScreen()),
        _tile(context, "Settings", Icons.settings, SettingsScreen()),
        _tile(context, "About Us", Icons.info, AboutUsScreen()),
        _tile(context, "Privacy", Icons.lock, PrivacyPolicyScreen()),
        Divider(),
        _tile(context, "Logout", Icons.exit_to_app, LogoutScreen()),
      ]),
    );
  }
  Widget _tile(BuildContext context, String t, IconData i, Widget screen) => ListTile(
      leading: Icon(i), title: Text(t), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => screen))
  );
}
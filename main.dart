import 'package:flutter/material.dart';

void main() => runApp(const DealHubApp());

class DealHubApp extends StatelessWidget {
  const DealHubApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Deal Hub', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6B4F))),
    home: const Marketplace(),
  );
}

class Listing {
  String title, price, category, condition, location, description, seller;
  bool sold;
  Listing({required this.title, required this.price, required this.category,
    required this.condition, required this.location, required this.description,
    required this.seller, this.sold = false});
}

final listings = <Listing>[
  Listing(title:'Clean New Fridge Freezer', price:'₦350,000',
    category:'Electronics', condition:'New', location:'Yola, Adamawa',
    description:'Clean and ready to use fridge freezer.', seller:'Verified Seller'),
  Listing(title:'Android Smartphone', price:'₦280,000',
    category:'Phones', condition:'Used', location:'Yola, Adamawa',
    description:'Good condition smartphone.', seller:'Verified Seller'),
];

class Marketplace extends StatefulWidget {
  const Marketplace({super.key});
  @override State<Marketplace> createState() => _MarketplaceState();
}

class _MarketplaceState extends State<Marketplace> {
  int tab = 0;
  String search = '';

  @override
  Widget build(BuildContext context) {
    final shown = listings.where((x) =>
      !x.sold && (search.isEmpty ||
      x.title.toLowerCase().contains(search.toLowerCase()) ||
      x.category.toLowerCase().contains(search.toLowerCase()))).toList();

    final pages = [
      HomePage(items: shown, onSearch: (v) => setState(() => search = v),
        onCategory: (v) => setState(() => search = v)),
      const Center(child: Text('Saved deals')),
      SellPage(onPublished: (item) {
        setState(() { listings.insert(0, item); tab = 0; });
      }),
      const Center(child: Text('Messages')),
      const Center(child: Text('Profile')),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Deal Hub',
        style: TextStyle(fontWeight: FontWeight.w800))),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label:'Home'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label:'Saved'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), label:'Sell'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label:'Messages'),
          NavigationDestination(icon: Icon(Icons.person_outline), label:'Profile'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final List<Listing> items;
  final ValueChanged<String> onSearch, onCategory;
  const HomePage({super.key, required this.items, required this.onSearch, required this.onCategory});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('Find your next deal',
        style: TextStyle(fontSize:27, fontWeight:FontWeight.w800)),
      const SizedBox(height:14),
      TextField(onChanged:onSearch,
        decoration: const InputDecoration(prefixIcon:Icon(Icons.search),
          hintText:'Search products...')),
      const SizedBox(height:20),
      const Text('Categories', style:TextStyle(fontSize:19,fontWeight:FontWeight.w700)),
      const SizedBox(height:8),
      Wrap(spacing:8, children:[
        'Electronics','Phones','Fashion','Vehicles','Property','Services','Agriculture'
      ].map((c)=>ActionChip(label:Text(c),onPressed:()=>onCategory(c))).toList()),
      const SizedBox(height:22),
      Text('Available deals (${items.length})',
        style:const TextStyle(fontSize:19,fontWeight:FontWeight.w700)),
      const SizedBox(height:10),
      ...items.map((x)=>Card(child:ListTile(
        leading:const CircleAvatar(child:Icon(Icons.image_outlined)),
        title:Text(x.title,style:const TextStyle(fontWeight:FontWeight.w700)),
        subtitle:Text('${x.price}\n${x.location}'), isThreeLine:true,
        trailing:const Icon(Icons.chevron_right),
        onTap:()=>Navigator.push(context,
          MaterialPageRoute(builder:(_)=>DetailsPage(item:x))),
      ))),
    ],
  );
}

class DetailsPage extends StatefulWidget {
  final Listing item;
  const DetailsPage({super.key,required this.item});
  @override State<DetailsPage> createState()=>_DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  bool saved=false;
  @override
  Widget build(BuildContext context) {
    final p=widget.item;
    return Scaffold(
      appBar:AppBar(title:const Text('Deal details'),
        actions:[IconButton(onPressed:()=>setState(()=>saved=!saved),
          icon:Icon(saved?Icons.favorite:Icons.favorite_border))]),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        Container(height:220,decoration:BoxDecoration(color:Colors.grey.shade200,
          borderRadius:BorderRadius.circular(18)),
          child:const Icon(Icons.image_outlined,size:70)),
        const SizedBox(height:18),
        Text(p.title,style:const TextStyle(fontSize:26,fontWeight:FontWeight.w800)),
        const SizedBox(height:6),
        Text(p.price,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w700)),
        Wrap(spacing:8,children:[Chip(label:Text(p.category)),Chip(label:Text(p.condition))]),
        Row(children:[const Icon(Icons.verified,color:Color(0xFF0B6B4F)),
          const SizedBox(width:6),Text(p.seller,style:const TextStyle(fontWeight:FontWeight.w700))]),
        const SizedBox(height:6),Text(p.location),
        const Divider(height:30),
        const Text('Description',style:TextStyle(fontSize:18,fontWeight:FontWeight.w700)),
        const SizedBox(height:6),Text(p.description),
        const SizedBox(height:24),
        FilledButton.icon(
          onPressed:p.sold?null:()=>Navigator.push(context,
            MaterialPageRoute(builder:(_)=>ChatPage(item:p))),
          icon:const Icon(Icons.chat_bubble_outline),
          label:Text(p.sold?'Sold':'Contact seller'),
          style:FilledButton.styleFrom(minimumSize:const Size.fromHeight(54))),
        const SizedBox(height:10),
        OutlinedButton(
          onPressed:p.sold?null:()=>Navigator.push(context,
            MaterialPageRoute(builder:(_)=>ChatPage(item:p,
              starter:'Hello, I want to buy your ${p.title}.'))),
          child:const Text('I want to buy this'),
          style:OutlinedButton.styleFrom(minimumSize:const Size.fromHeight(54))),
      ]),
    );
  }
}

class ChatPage extends StatefulWidget {
  final Listing item; final String? starter;
  const ChatPage({super.key,required this.item,this.starter});
  @override State<ChatPage> createState()=>_ChatPageState();
}
class _ChatPageState extends State<ChatPage> {
  final messages=<String>[];
  final controller=TextEditingController();
  @override void initState(){super.initState();if(widget.starter!=null)messages.add(widget.starter!);}
  @override void dispose(){controller.dispose();super.dispose();}
  void send(){final t=controller.text.trim();if(t.isEmpty)return;
    setState((){messages.add(t);controller.clear();});}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.item.seller)),
    body:Column(children:[
      Expanded(child:ListView.builder(padding:const EdgeInsets.all(16),
        itemCount:messages.length,itemBuilder:(_,i)=>Align(
          alignment:Alignment.centerRight,
          child:Container(margin:const EdgeInsets.only(bottom:8),
            padding:const EdgeInsets.all(12),
            decoration:BoxDecoration(color:const Color(0xFF0B6B4F),
              borderRadius:BorderRadius.circular(14)),
            child:Text(messages[i],style:const TextStyle(color:Colors.white)))))),
      SafeArea(child:Row(children:[
        Expanded(child:Padding(padding:const EdgeInsets.all(8),
          child:TextField(controller:controller,
            decoration:const InputDecoration(hintText:'Message seller...')))),
        IconButton(onPressed:send,icon:const Icon(Icons.send))
      ]))
    ]));
}

class SellPage extends StatefulWidget {
  final ValueChanged<Listing> onPublished;
  const SellPage({super.key,required this.onPublished});
  @override State<SellPage> createState()=>_SellPageState();
}
class _SellPageState extends State<SellPage> {
  final title=TextEditingController(),price=TextEditingController(),
    location=TextEditingController(),description=TextEditingController();
  String category='Electronics',condition='New';
  @override void dispose(){title.dispose();price.dispose();location.dispose();description.dispose();super.dispose();}
  void publish(){
    if(title.text.trim().isEmpty||price.text.trim().isEmpty||location.text.trim().isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Add title, price and location.')));return;
    }
    widget.onPublished(Listing(title:title.text.trim(),
      price:price.text.trim().startsWith('₦')?price.text.trim():'₦${price.text.trim()}',
      category:category,condition:condition,location:location.text.trim(),
      description:description.text.trim().isEmpty?'No description provided.':description.text.trim(),
      seller:'Verified Seller'));
  }
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Sell a deal',style:TextStyle(fontSize:27,fontWeight:FontWeight.w800)),
    const SizedBox(height:16),
    Container(height:120,decoration:BoxDecoration(color:Colors.white,
      borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.grey.shade300)),
      child:const Center(child:Icon(Icons.add_photo_alternate_outlined,size:45))),
    const SizedBox(height:12),
    TextField(controller:title,decoration:const InputDecoration(labelText:'Product/service title *')),
    const SizedBox(height:12),
    TextField(controller:price,keyboardType:TextInputType.number,
      decoration:const InputDecoration(labelText:'Price (₦) *')),
    const SizedBox(height:12),
    DropdownButtonFormField<String>(value:category,
      decoration:const InputDecoration(labelText:'Category'),
      items:['Electronics','Phones','Fashion','Vehicles','Property','Services','Agriculture','Others']
        .map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),
      onChanged:(v)=>setState(()=>category=v!)),
    const SizedBox(height:12),
    DropdownButtonFormField<String>(value:condition,
      decoration:const InputDecoration(labelText:'Condition'),
      items:['New','Used','Refurbished'].map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),
      onChanged:(v)=>setState(()=>condition=v!)),
    const SizedBox(height:12),
    TextField(controller:location,decoration:const InputDecoration(labelText:'Location *')),
    const SizedBox(height:12),
    TextField(controller:description,maxLines:4,
      decoration:const InputDecoration(labelText:'Description')),
    const SizedBox(height:20),
    FilledButton(onPressed:publish,style:FilledButton.styleFrom(
      minimumSize:const Size.fromHeight(54)),child:const Text('Publish deal'))
  ]);
}

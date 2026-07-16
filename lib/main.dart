import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
  runApp(const CinemaSeatApp());
}

const red = Color(0xffe51d29);
const bg = Color(0xff070b12);
const card = Color(0xff111722);

class CinemaSeatApp extends StatelessWidget {
  const CinemaSeatApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Cinema Seat',
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: bg,
          textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
          colorScheme: const ColorScheme.dark(primary: red, surface: card),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xff151a24),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        home: const AuthGate(),
      );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (_, snap) => snap.data == null ? const LoginPage() : const Shell(),
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool register = false, loading = false;

  Future<void> submit() async {
    setState(() => loading = true);
    try {
      if (register) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email.text, password: pass.text);
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text, password: pass.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Gagal masuk')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xff05070c), Color(0xff111827)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Center(
            child: Container(
              width: 1120,
              height: 620,
              padding: const EdgeInsets.all(34),
              decoration: panel(image: true),
              child: Row(children: [
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.local_movies_rounded, color: red, size: 72),
                  richLogo(34),
                  const SizedBox(height: 8),
                  const Text('Book Your Favorite Movie'),
                ])),
                SizedBox(width: 420, child: Glass(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Welcome Back!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const Text('Masuk untuk melanjutkan'),
                  const SizedBox(height: 26),
                  TextField(controller: email, decoration: const InputDecoration(labelText: 'Email', hintText: 'Masukkan email')),
                  const SizedBox(height: 14),
                  TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password', hintText: 'Masukkan password', suffixIcon: Icon(Icons.visibility_outlined))),
                  const SizedBox(height: 18),
                  FilledButton(onPressed: loading ? null : submit, style: btn(), child: Text(loading ? 'Memproses...' : (register ? 'Daftar' : 'Masuk'))),
                  TextButton(onPressed: () => setState(() => register = !register), child: Text(register ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar di sini')),
                ]))),
              ]),
            ),
          ),
        ),
      );
}

class Shell extends StatefulWidget { const Shell({super.key}); @override State<Shell> createState()=>_ShellState(); }
class _ShellState extends State<Shell> { int page=0; @override Widget build(BuildContext context)=>Scaffold(body: Row(children:[Nav(page:page,on:(i)=>setState(()=>page=i)), Expanded(child:[const Dashboard(), const FilmPage(), const SchedulePage(), const OrdersPage(), const ProfilePage()][page]) ])); }

class Nav extends StatelessWidget { final int page; final ValueChanged<int> on; const Nav({super.key, required this.page, required this.on}); @override Widget build(BuildContext context)=>Container(width:230,padding:const EdgeInsets.all(22),decoration:const BoxDecoration(color:Color(0xff0b111b),border:Border(right:BorderSide(color:Colors.white12))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[richLogo(18),const SizedBox(height:35),...['Dashboard','Film','Jadwal','Pesanan','Profil'].asMap().entries.map((e)=>Padding(padding:const EdgeInsets.only(bottom:10),child:FilledButton.icon(onPressed:()=>on(e.key),style:FilledButton.styleFrom(backgroundColor:page==e.key?red:Colors.transparent,alignment:Alignment.centerLeft),icon:Icon([Icons.dashboard,Icons.movie,Icons.calendar_month,Icons.receipt,Icons.person][e.key],size:18),label:Text(e.value)))),const Spacer(),TextButton.icon(onPressed:()=>FirebaseAuth.instance.signOut(),icon:const Icon(Icons.logout),label:const Text('Logout'))])); }

class Dashboard extends StatelessWidget { const Dashboard({super.key}); @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(34),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[topBar(context),const SizedBox(height:30),Text('Halo, Devliana! 👋',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w800)),const Text('Selamat datang kembali di Cinema Seat'),const SizedBox(height:24),const Row(children:[Stat('12','Film Tersedia',Icons.movie),Stat('120','Tiket Terjual',Icons.confirmation_num),Stat('350','Kursi Tersedia',Icons.chair),Stat('56','Pengguna',Icons.person)]),const SizedBox(height:28),sectionTitle('Film Sedang Tayang'),const SizedBox(height:14),Expanded(child:MovieGrid(limit:5))])); }

class FilmPage extends StatelessWidget { const FilmPage({super.key}); @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[topBar(context),const SizedBox(height:24),sectionTitle('Daftar Film'),const SizedBox(height:16),Expanded(child:MovieGrid())])); }
class SchedulePage extends StatelessWidget { const SchedulePage({super.key}); @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Row(children:[Expanded(child:Glass(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[sectionTitle('Pilih Jadwal'),const SizedBox(height:18),const MovieTile(movie: demoMovie),const SizedBox(height:18),const Text('Pilih Tanggal'),Wrap(spacing:10,children:['17 Mei','18 Mei','19 Mei','20 Mei'].map((d)=>ChoiceChip(label:Text(d),selected:d=='18 Mei')).toList()),const SizedBox(height:18),const Text('Pilih Jam'),Wrap(spacing:10,children:['12:00','15:00','18:00','21:00'].map((d)=>ChoiceChip(label:Text(d),selected:d=='18:00')).toList()),const Spacer(),FilledButton(onPressed:(){},style:btn(),child:const Text('Lanjut Pilih Kursi'))]))),const SizedBox(width:22),Expanded(child:SeatPicker())])); }
class OrdersPage extends StatelessWidget { const OrdersPage({super.key}); @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Glass(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[sectionTitle('Ringkasan Pemesanan'),const MovieTile(movie: demoMovie),const Divider(height:36),info('Tanggal','18 Mei 2025'),info('Jam','18:00'),info('Kursi','C5, C6'),info('Total Harga','Rp100.000'),const SizedBox(height:20),...['Transfer Bank','E-Wallet','Credit / Debit Card'].map((e)=>RadioListTile(value:e,groupValue:'E-Wallet',onChanged:(_){},title:Text(e))),const Spacer(),FilledButton(onPressed:(){FirebaseFirestore.instance.collection('orders').add({'movie':'Avengers Endgame','seats':['C5','C6'],'total':100000,'createdAt':FieldValue.serverTimestamp()});},style:btn(),child:const Text('Bayar Sekarang'))]))); }
class ProfilePage extends StatelessWidget { const ProfilePage({super.key}); @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(28),child:Glass(child:Column(children:[const CircleAvatar(radius:58,backgroundImage:NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=300')),const SizedBox(height:16),Text('Devliana Tensa Nanul',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w800)),const Text('Mahasiswa'),const Divider(height:40),info('Email',FirebaseAuth.instance.currentUser?.email ?? 'devlianatnanul@gmail.com'),info('No. HP','0821 4426 7826'),info('Jenis Kelamin','Perempuan'),info('Tanggal Lahir','10 Desember 2004'),const Spacer(),FilledButton(onPressed:(){},style:btn(),child:const Text('Edit Profil'))]))); }

class SeatPicker extends StatefulWidget { const SeatPicker({super.key}); @override State<SeatPicker> createState()=>_SeatPickerState(); }
class _SeatPickerState extends State<SeatPicker>{ final selected=<String>{'C5','C6'}; @override Widget build(BuildContext context)=>Glass(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[sectionTitle('Pilih Kursi'),const SizedBox(height:18),const Center(child:Text('SCREEN')),const SizedBox(height:18),...List.generate(7,(r)=>Row(mainAxisAlignment:MainAxisAlignment.center,children:[Text(String.fromCharCode(65+r)),...List.generate(8,(c){final id='${String.fromCharCode(65+r)}${c+1}';final on=selected.contains(id);return Padding(padding:const EdgeInsets.all(4),child:InkWell(onTap:()=>setState(()=>on?selected.remove(id):selected.add(id)),child:Container(width:26,height:26,decoration:BoxDecoration(color:on?red:Colors.transparent,border:Border.all(color:Colors.white38),borderRadius:BorderRadius.circular(5)),child:on?Center(child:Text('${c+1}',style:const TextStyle(fontSize:9))):null)));}),Text(String.fromCharCode(65+r))])),const Spacer(),info('Kursi Dipilih',selected.join(', ')),info('Total','Rp${selected.length*50000}'),FilledButton(onPressed:(){},style:btn(),child:const Text('Lanjut Pembayaran'))]));}

const demoMovie = Movie('Avengers Endgame','Action, Adventure','9.2','https://image.tmdb.org/t/p/w500/or06FN3Dka5tukK1e9sl16pB3iy.jpg');
class Movie { final String title, genre, rating, poster; const Movie(this.title,this.genre,this.rating,this.poster); }
final movies=[demoMovie,const Movie('Spider-Man No Way Home','Action, Adventure','8.7','https://image.tmdb.org/t/p/w500/1g0dhYtq4irTY1GPXvft6k4YLjm.jpg'),const Movie('The Batman','Action, Crime','8.5','https://image.tmdb.org/t/p/w500/74xTEgt7R36Fpooo50r9T25onhq.jpg'),const Movie('Dune: Part Two','Sci-Fi, Adventure','8.9','https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg'),const Movie('Joker','Crime, Drama','8.4','https://image.tmdb.org/t/p/w500/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg'),const Movie('Fast X','Action, Crime','7.1','https://image.tmdb.org/t/p/w500/fiVW06jE7z9YnO4trhaMEdclSiC.jpg')];

class MovieGrid extends StatelessWidget { final int? limit; const MovieGrid({super.key,this.limit}); @override Widget build(BuildContext context){final data=movies.take(limit??movies.length).toList();return GridView.builder(gridDelegate:const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:210,childAspectRatio:.62,crossAxisSpacing:16,mainAxisSpacing:16),itemCount:data.length,itemBuilder:(_,i)=>MovieCard(movie:data[i]));}}
class MovieCard extends StatelessWidget { final Movie movie; const MovieCard({super.key,required this.movie}); @override Widget build(BuildContext context)=>Glass(padding:8,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.network(movie.poster,fit:BoxFit.cover,width:double.infinity))),const SizedBox(height:8),Text(movie.title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800)),Text(movie.genre,style:const TextStyle(fontSize:12,color:Colors.white60)),Text('⭐ ${movie.rating}'),const SizedBox(height:8),FilledButton(onPressed:(){},style:btn(),child:const Text('Pesan Tiket'))]));}
class MovieTile extends StatelessWidget { final Movie movie; const MovieTile({super.key,required this.movie}); @override Widget build(BuildContext context)=>Row(children:[ClipRRect(borderRadius:BorderRadius.circular(8),child:Image.network(movie.poster,width:105,height:145,fit:BoxFit.cover)),const SizedBox(width:18),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(movie.title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18)),Text(movie.genre),Text('Rating ⭐ ${movie.rating}'),const Text('Sinopsis singkat film pilihan dengan pengalaman pemesanan tiket modern.')]))]);}
class Stat extends StatelessWidget { final String n,l; final IconData i; const Stat(this.n,this.l,this.i,{super.key}); @override Widget build(BuildContext context)=>Expanded(child:Glass(child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(n,style:const TextStyle(fontSize:28,fontWeight:FontWeight.w900)),Text(l)])),Icon(i,color:red,size:32)])));}
class Glass extends StatelessWidget { final Widget child; final double padding; const Glass({super.key,required this.child,this.padding=22}); @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(right:14),padding:EdgeInsets.all(padding),decoration:panel(),child:child);}
BoxDecoration panel({bool image=false})=>BoxDecoration(borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white12),gradient:LinearGradient(colors:[card.withOpacity(.96),const Color(0xff0b1019).withOpacity(.96)]),boxShadow:const [BoxShadow(color:Colors.black54,blurRadius:28)]);
ButtonStyle btn()=>FilledButton.styleFrom(backgroundColor:red,minimumSize:const Size.fromHeight(46),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(9)));
Widget richLogo(double size)=>RichText(text:TextSpan(style:TextStyle(fontSize:size,fontWeight:FontWeight.w900),children:const [TextSpan(text:'Cinema '),TextSpan(text:'Seat',style:TextStyle(color:red))]));
Widget sectionTitle(String s)=>Text(s,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900));
Widget info(String a,String b)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[Text(a,style:const TextStyle(color:Colors.white70)),const Spacer(),Text(b,style:const TextStyle(fontWeight:FontWeight.w700))]));
Widget topBar(BuildContext context)=>Row(children:[SizedBox(width:420,child:TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Cari film, bioskop, atau genre...'))),const Spacer(),IconButton(onPressed:(){},icon:const Icon(Icons.notifications_none)),PopupMenuButton(itemBuilder:(_)=>['Profil Saya','Edit Profil','Riwayat Pemesanan','Ganti Password','Logout'].map((e)=>PopupMenuItem(value:e,child:Text(e))).toList(),onSelected:(v){if(v=='Logout')FirebaseAuth.instance.signOut();},child:const CircleAvatar(backgroundImage:NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100')))]);

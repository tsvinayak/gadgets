import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';



class CheckoutScreen extends StatelessWidget {
  final Map<String, dynamic> product;

   CheckoutScreen({
    super.key, required this.product
  });

  @override
  Widget build(BuildContext context) {
    final double price = double.parse(
      product['price'].toString().replaceAll(RegExp(r'[^0-9.]'), ''),
    );


    const orange = Color(0xFFFF7A00);
    const greyText = Color(0xFF7A7A7A);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _TopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProductSummary(
                      imageUrl: product['image'],
                      name: product['name'],
                      price: price,
                      note: 'Including taxes and duties',
                      priceColor: orange,
                      noteColor: greyText,
                    ),


                    SizedBox(height: 16),
                    _ShippingSelector(),
                     SizedBox(height: 20),
                    const _SectionTitle(title: 'Payment method'),
                     SizedBox(height: 12),
                    const _PaymentCardsCarousel(),
                     SizedBox(height: 20),
                    const _SectionTitle(title: 'Quick pay'),
                     SizedBox(height: 12),
                    const _QuickPayButtonsRow(),
                     SizedBox(height: 24),
                    const _SectionTitle(title: 'Price breakdown'),
                     SizedBox(height: 12),
                    _PriceBreakdown(
                      subtotal: price,
                      shipping: 0,
                      total: price,
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: _FinalizeButton(
          label: 'Finalize Purchase',
          gradient: const LinearGradient(
            colors: [Color(0xFFFFA338), Color(0xFFFF7A00), Color(0xFFF15A24)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          onPressed: () {
            // Handle finalize action
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          _SoftIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 8),
          const Text(
            'Checkout',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductSummary extends StatelessWidget {
  final String imageUrl;
  final String name;
  final double price;
  final String note;
  final Color priceColor;
  final Color noteColor;

  const _ProductSummary({
    required this.imageUrl,
    required this.name,
    required this.price,
    required this.note,
    required this.priceColor,
    required this.noteColor,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '\$${price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: priceColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  note,
                  style: TextStyle(
                    fontSize: 12,
                    color: noteColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _ShippingSelector extends StatefulWidget {
  const _ShippingSelector();

  @override
  State<_ShippingSelector> createState() => _ShippingSelectorState();
}

class _ShippingSelectorState extends State<_ShippingSelector> {
  int selectedIndex = 0; // 0: Home delivery, 1: Pick up in store

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(10),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7FA),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            _PillOption(
              label: 'Home delivery',
              selected: selectedIndex == 0,
              onTap: () => setState(() => selectedIndex = 0),
            ),
            _PillOption(
              label: 'Pick up in store',
              selected: selectedIndex == 1,
              onTap: () => setState(() => selectedIndex = 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PillOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? Colors.white : Colors.transparent;
    final fg = selected ? Colors.black : const Color(0xFF7A7A7A);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(26),
            boxShadow: selected
                ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentCardsCarousel extends StatefulWidget {
  const _PaymentCardsCarousel();

  @override
  State<_PaymentCardsCarousel> createState() => _PaymentCardsCarouselState();
}

class _PaymentCardsCarouselState extends State<_PaymentCardsCarousel> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _PaymentCardData(
        brand: 'VISA',
        gradient: const LinearGradient(
          colors: [Color(0xFFFFA338), Color(0xFFFF7A00), Color(0xFFF15A24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        masked: '•••• 9216',
        expiry: '12/27',
      ),
      const _PaymentCardData(
        brand: 'CREDIT',
        gradient: LinearGradient(
          colors: [Color(0xFF9B5CFF), Color(0xFF6E36D8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        masked: '•••• 4482',
        expiry: '08/26',
      ),
    ];

    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final c = cards[index];
          final isSelected = selected == index;
          return GestureDetector(
            onTap: () => setState(() => selected = index),
            child: _PaymentCard(
              data: c,
              isSelected: isSelected,
            ),
          );
        },
      ),
    );
  }
}

class _PaymentCardData {
  final String brand;
  final LinearGradient gradient;
  final String masked;
  final String expiry;

  const _PaymentCardData({
    required this.brand,
    required this.gradient,
    required this.masked,
    required this.expiry,
  });
}

class _PaymentCard extends StatelessWidget {
  final _PaymentCardData data;
  final bool isSelected;

  const _PaymentCard({
    required this.data,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: data.gradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isSelected ? 0.18 : 0.10),
            blurRadius: isSelected ? 16 : 12,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(isSelected ? 0.35 : 0.20),
          width: 0.8,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _VisaBadge(text: data.brand),
                const Spacer(),
                Icon(
                  Icons.check_circle_rounded,
                  color: isSelected ? Colors.white : Colors.white.withOpacity(0.6),
                  size: 22,
                )
              ],
            ),
            const Spacer(),
            Text(
              data.masked,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Exp ${data.expiry}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 38,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VisaBadge extends StatelessWidget {
  final String text;

  const _VisaBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _QuickPayButtonsRow extends StatelessWidget {
  const _QuickPayButtonsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: _QuickPayButton(label: 'Google Pay', icon: Icons.payments_rounded)),
        SizedBox(width: 10),
        Expanded(child: _QuickPayButton(label: 'Apple Pay', icon: Icons.apple)),
        SizedBox(width: 10),
        Expanded(child: _QuickPayButton(label: 'PayPal', icon: Icons.account_balance_wallet_rounded)),
      ],
    );
  }
}

class _QuickPayButton extends StatelessWidget {
  final String label;
  final IconData icon;

  const _QuickPayButton({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: Colors.black),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceBreakdown extends StatelessWidget {
  final double subtotal;
  final double shipping;
  final double total;

  const _PriceBreakdown({
    required this.subtotal,
    required this.shipping,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          _PriceRow(label: 'Subtotal', value: '\$${subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _PriceRow(
            label: 'Shipping',
            value: shipping == 0 ? 'Free' : '\$${shipping.toStringAsFixed(2)}',
            valueColor: const Color(0xFF2DA44E),
          ),
          const Divider(height: 20, thickness: 0.8),
          _PriceRow(
            label: 'Total',
            value: '\$${total.toStringAsFixed(2)}',
            bold: true,
          ),
        ],
      ),
    );
  }
}


class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 16 : 14,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
      color: Colors.black,
    );

    final valueStyle = style.copyWith(
      color: valueColor ?? Colors.black,
    );

    return Row(
      children: [
        Text(label, style: style),
        const Spacer(),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class _FinalizeButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Gradient gradient;

  const _FinalizeButton({
    required this.label,
    required this.onPressed,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF15A24).withOpacity(0.32),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 16,
        color: Colors.black,
      ),
    );
  }
}

class _SoftIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SoftIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: const Color(0xFFECECEC)),
        ),
        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Colors.black),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _Card({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: child,
    );
  }
}


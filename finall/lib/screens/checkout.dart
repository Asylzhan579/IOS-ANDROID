import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/store.dart';
import '../widgets/ui.dart';

class Checkout extends StatefulWidget {
  final String initial;
  const Checkout(this.initial, {super.key});
  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  late final address = TextEditingController(text: widget.initial);
  bool error = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final ok = await context.read<Store>().checkout(
      address.text.trim(),
      context.read<CartProvider>(),
      '${name.text.trim()} · +7${phone.text}',
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Store>();
    return Scaffold(
      appBar: AppBar(title: const Text('Доставка')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Алматы', style: bold),
            gap,
            const Text(
              'Учебный заказ сохранится на этом устройстве. Используйте вымышленные данные.',
            ),
            gap,
            TextFormField(
              controller: name,
              enabled: !s.busy,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Имя получателя'),
              validator: (value) {
                if (value == null || value.trim().length < 2) {
                  return 'Укажите имя';
                }
                return null;
              },
            ),
            gap,
            TextFormField(
              controller: phone,
              enabled: !s.busy,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: 'Телефон',
                prefixText: '+7 ',
              ),
              validator: (value) {
                if (value == null || value.length != 10) {
                  return 'Введите 10 цифр после +7';
                }
                return null;
              },
            ),
            gap,
            TextFormField(
              controller: address,
              enabled: !s.busy,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Улица, дом, квартира',
              ),
              validator: (value) {
                if (value == null || value.trim().length < 5) {
                  return 'Укажите улицу и дом';
                }
                return null;
              },
            ),
            gap,
            Text(
              'При получении  ·  ${money(context.watch<CartProvider>().total)}',
            ),
            gap,
            if (error)
              const Text(
                'Не удалось сохранить заказ. Проверьте свободное место.',
              ),
            FilledButton(
              onPressed: s.busy ? null : submit,
              child: Text(
                s.busy
                    ? 'Сохраняем…'
                    : error
                    ? 'Повторить'
                    : 'Подтвердить заказ',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

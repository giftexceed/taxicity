import 'package:flutter/material.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF6C1A),
      body: Column(
        children: [
          const SizedBox(height: 50),
          const HeaderSection(),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const WalletContent(),
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 10),
        const CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(Icons.close, color: Colors.black),
        ),
        const Spacer(),
        const Text(
          'Wallet',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}

class WalletContent extends StatelessWidget {
  const WalletContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          SizedBox(
            width: 200,
            height: 45,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.black, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Add Money',
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const BalanceSummary(),
          const SizedBox(height: 30),
          const TransactionsHeader(),
          const SizedBox(height: 10),
          const TransactionsList(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class BalanceSummary extends StatelessWidget {
  const BalanceSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: const [
        BalanceCard(label: 'Available Balance', amount: '500'),
        BalanceCard(label: 'Total Spent', amount: '2000'),
      ],
    );
  }
}

class BalanceCard extends StatelessWidget {
  final String label;
  final String amount;

  const BalanceCard({required this.label, required this.amount, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 90,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAE6),
        border: Border.all(color: const Color(0xFFFFA24C)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            amount,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF6C1A),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFFF6C1A),
            ),
          ),
        ],
      ),
    );
  }
}

class TransactionsHeader extends StatelessWidget {
  const TransactionsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        Text(
          'Transactions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          'See All',
          style: TextStyle(fontSize: 14, color: Color(0xFFFF6C1A)),
        ),
      ],
    );
  }
}

class TransactionsList extends StatelessWidget {
  const TransactionsList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        TransactionTile(
            name: 'Welton',
            time: 'Today at 09:20 am',
            amount: '550',
            isIncome: false),
        TransactionTile(
            name: 'Nathsam',
            time: 'Today at 09:20 am',
            amount: '2000',
            isIncome: true),
        TransactionTile(
            name: 'Welton',
            time: 'Today at 09:20 am',
            amount: '550',
            isIncome: false),
        TransactionTile(
            name: 'Nathsam',
            time: 'Today at 09:20 am',
            amount: '2000',
            isIncome: true),
        TransactionTile(
            name: 'Nathsam',
            time: 'Today at 09:20 am',
            amount: '2000',
            isIncome: true),
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  final String name;
  final String time;
  final String amount;
  final bool isIncome;

  const TransactionTile({
    required this.name,
    required this.time,
    required this.amount,
    required this.isIncome,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFFFCC80)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                isIncome ? const Color(0xFFD6F5D6) : const Color(0xFFFCD6D6),
            child: Icon(
              isIncome ? Icons.check : Icons.arrow_upward,
              color: isIncome ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  time,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

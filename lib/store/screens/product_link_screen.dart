import 'package:flutter/material.dart';

import '../../widgets/bean_loader.dart';
import '../models/product.dart';
import '../services/product_api.dart';
import 'product_detail_screen.dart';

/// Opened from a deep link: we only know the id, so load the product first.
class ProductLinkScreen extends StatefulWidget {
  final int productId;
  final ProductApi? api;

  const ProductLinkScreen({super.key, required this.productId, this.api});

  @override
  State<ProductLinkScreen> createState() => _ProductLinkScreenState();
}

class _ProductLinkScreenState extends State<ProductLinkScreen> {
  late final ProductApi _api = widget.api ?? ProductApi();
  late Future<Product> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchProduct(widget.productId);
  }

  void _retry() {
    setState(() => _future = _api.fetchProduct(widget.productId));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ProductDetailScreen(product: snapshot.data!);
        }

        return Scaffold(
          appBar: AppBar(title: Text('Product #${widget.productId}')),
          body: Center(
            child: snapshot.hasError
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.link_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          snapshot.error.toString(),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _retry,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : const BeanLoader(size: 64),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import '../models/transaction_item.dart';
import 'transaction_card.dart';

class KanbanColumn extends StatefulWidget {
  final String title;
  final Color color;
  final List<TransactionItem> transactions;
  final Function(TransactionItem, [bool delete])? onAccept;

  const KanbanColumn({
    Key? key,
    required this.title,
    required this.color,
    required this.transactions,
    this.onAccept,
  }) : super(key: key);

  @override
  State<KanbanColumn> createState() => _KanbanColumnState();
}

class _KanbanColumnState extends State<KanbanColumn> {
  bool _isHighlighted = false;
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  late List<TransactionItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.transactions);
  }

  @override
  void didUpdateWidget(covariant KanbanColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncAnimatedList(widget.transactions);
    });
  }

  void _syncAnimatedList(List<TransactionItem> newList) {
    final currentItems = List.from(_items);

    // Remove items that no longer exist
    for (var item in currentItems) {
      if (!newList.contains(item)) {
        int index = _items.indexOf(item);
        if (index >= 0 && index < _items.length) {
          _items.removeAt(index);
          _listKey.currentState?.removeItem(
            index,
            (context, animation) => _buildItem(item, animation),
            duration: Duration(milliseconds: 300),
          );
        }
      }
    }

    // Add new items
    for (int i = 0; i < newList.length; i++) {
      if (!_items.contains(newList[i])) {
        _items.insert(i, newList[i]);
        _listKey.currentState?.insertItem(
          i,
          duration: Duration(milliseconds: 300),
        );
      }
    }
  }

  Widget _buildItem(TransactionItem tx, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      axis: Axis.vertical,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Draggable<TransactionItem>(
          data: tx,
          feedback: Material(
            elevation: 6,
            color: Colors.transparent,
            child: SizedBox(width: 280, child: TransactionCard(transaction: tx)),
          ),
          childWhenDragging: Opacity(
            opacity: 0.5,
            child: TransactionCard(transaction: tx),
          ),
          child: TransactionCard(
            transaction: tx,
            onDelete: () {
              final int index = _items.indexOf(tx);
              if (index >= 0) {
                _listKey.currentState?.removeItem(
                  index,
                  (context, animation) => _buildItem(tx, animation),
                  duration: Duration(milliseconds: 300),
                );
                _items.removeAt(index);
                if (widget.onAccept != null) widget.onAccept!(tx, true);
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DragTarget<TransactionItem>(
      onWillAccept: (_) {
        setState(() {
          _isHighlighted = true;
        });
        return true;
      },
      onLeave: (_) {
        setState(() {
          _isHighlighted = false;
        });
      },
      onAccept: (tx) {
        setState(() {
          _isHighlighted = false;
        });
        tx.column = widget.title;
        if (widget.onAccept != null) widget.onAccept!(tx);
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 300,
          margin: EdgeInsets.all(8),
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _isHighlighted
                ? widget.color.withOpacity(0.3)
                : widget.color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                ),
              ),
              SizedBox(height: 10),
              Expanded(
                child: AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) {
                    return _buildItem(_items[index], animation);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

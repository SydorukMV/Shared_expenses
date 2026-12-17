import 'package:flutter/material.dart';

import 'package:shared_expenses/data/models/expense.dart';
import 'package:shared_expenses/data/models/expense_category.dart';
import 'package:shared_expenses/data/models/expense_group.dart';
import 'package:shared_expenses/data/models/member.dart';
import 'package:shared_expenses/data/models/settlement.dart';
import 'package:shared_expenses/data/models/split_method.dart';

abstract final class SampleData {
  static const _taras = Member(
    id: 'taras',
    name: 'Тарас Бондар',
    email: 'taras.bondar@example.com',
  );
  static const _iryna = Member(
    id: 'iryna',
    name: 'Ірина Мельник',
    email: 'iryna.melnyk@example.com',
  );
  static const _andrii = Member(id: 'andrii', name: 'Андрій Шевчук');
  static const _sofiia = Member(
    id: 'sofiia',
    name: 'Софія Ткачук',
    email: 'sofiia.tkachuk@example.com',
  );
  static const _maksym = Member(id: 'maksym', name: 'Максим Гнатюк');
  static const _kateryna = Member(id: 'kateryna', name: 'Катерина Лисенко');
  static const _bohdan = Member(id: 'bohdan', name: 'Богдан Кравець');

  static ({List<ExpenseGroup> groups, List<Expense> expenses}) seed(Member me) {
    final today = DateUtils.dateOnly(DateTime.now());
    DateTime daysAgo(int days) => DateUtils.addDaysToDate(today, -days);
    Map<String, int> equally(List<Member> members) => {
      for (final member in members) member.id: 1,
    };

    final groups = [
      ExpenseGroup(
        id: 'trip',
        name: 'Поїздка в Карпати',
        description: 'Відпочинок у Яремчі',
        ownerId: me.id,
        members: [me, _taras, _iryna, _andrii],
        category: ExpenseCategory.trip,
        createdAt: daysAgo(10),
      ),
      ExpenseGroup(
        id: 'flat',
        name: 'Квартира на Сихові',
        description: 'Оренда та комунальні послуги',
        ownerId: me.id,
        members: [me, _sofiia, _maksym],
        category: ExpenseCategory.housing,
        createdAt: daysAgo(40),
      ),
      ExpenseGroup(
        id: 'birthday',
        name: 'День народження Ірини',
        description: 'Подарунок і торт',
        ownerId: me.id,
        members: [me, _iryna, _taras, _kateryna, _bohdan],
        category: ExpenseCategory.celebration,
        createdAt: daysAgo(25),
        settlements: [
          Settlement(
            id: 'settlement-1',
            fromId: me.id,
            toId: _kateryna.id,
            amount: 62500,
            date: daysAgo(18),
          ),
        ],
      ),
    ];

    final expenses = [
      Expense(
        id: 'expense-1',
        groupId: 'trip',
        title: 'Кафе',
        amount: 90000,
        date: daysAgo(2),
        category: ExpenseCategory.cafe,
        payerId: _iryna.id,
        splitMethod: SplitMethod.amounts,
        split: {me.id: 30000, _iryna.id: 30000, _andrii.id: 30000},
      ),
      Expense(
        id: 'expense-2',
        groupId: 'trip',
        title: 'Продукти в АТБ',
        amount: 120000,
        date: daysAgo(3),
        category: ExpenseCategory.groceries,
        payerId: me.id,
        split: equally([me, _taras, _iryna]),
        comment: 'Закупівля продуктів на перші три дні поїздки',
      ),
      Expense(
        id: 'expense-3',
        groupId: 'trip',
        title: 'Оренда будиночка',
        amount: 320000,
        date: daysAgo(5),
        category: ExpenseCategory.housing,
        payerId: _taras.id,
        split: equally([me, _taras, _iryna, _andrii]),
      ),
      Expense(
        id: 'expense-4',
        groupId: 'trip',
        title: 'Квитки на потяг',
        amount: 160000,
        date: daysAgo(6),
        category: ExpenseCategory.transport,
        payerId: me.id,
        split: equally([me, _taras, _iryna, _andrii]),
      ),
      Expense(
        id: 'expense-5',
        groupId: 'flat',
        title: 'Комунальні послуги',
        amount: 105000,
        date: daysAgo(7),
        category: ExpenseCategory.utilities,
        payerId: _sofiia.id,
        split: equally([me, _sofiia, _maksym]),
        comment: 'Світло, вода й газ за минулий місяць',
      ),
      Expense(
        id: 'expense-6',
        groupId: 'birthday',
        title: 'Торт і подарунок',
        amount: 250000,
        date: daysAgo(20),
        category: ExpenseCategory.celebration,
        payerId: _kateryna.id,
        split: equally([me, _taras, _kateryna, _bohdan]),
      ),
    ];

    return (groups: groups, expenses: expenses);
  }
}

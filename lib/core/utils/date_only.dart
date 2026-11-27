/// Drops the time part so due dates compare and store as plain calendar days.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

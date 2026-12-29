package com.ahmed.color_your_day

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// ويدجتان صغيران منفصلان، كل واحد لغرض واحد:
// ١) «لوّن النهاردة»: لون وقلم النهاردة في الصفحة الحالية بس.
// ٢) «شبكة الشهر الحالي»: شبكة الشهر الحالي مصغرة بألوان الصفحة الحالية بس.
// البيانات مؤرخة بيومها؛ بعد نص الليل يظهر «يوم جديد» بدل بيانات امبارح.

fun openAppIntent(context: Context): PendingIntent {
    val intent = Intent(context, MainActivity::class.java).apply {
        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
    }
    return PendingIntent.getActivity(
        context, 0, intent,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )
}

private fun isFresh(data: SharedPreferences): Boolean {
    val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    return data.getString("cyd_date", null) == today
}

private fun swatchBitmap(color: Int): Bitmap {
    val bmp = Bitmap.createBitmap(96, 96, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bmp)
    val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    if (color == 0) {
        paint.color = 0xFFF1F4F8.toInt()
        canvas.drawRoundRect(RectF(4f, 4f, 92f, 92f), 18f, 18f, paint)
        paint.color = 0xFFB0BEC5.toInt()
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = 4f
        canvas.drawRoundRect(RectF(4f, 4f, 92f, 92f), 18f, 18f, paint)
    } else {
        paint.color = color
        canvas.drawRoundRect(RectF(4f, 4f, 92f, 92f), 18f, 18f, paint)
    }
    return bmp
}

/// ١) لوّن النهاردة بس (2x2).
class TodayWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray, data: SharedPreferences) {
        for (id in ids) {
            val v = RemoteViews(context.packageName, R.layout.widget_today)
            if (isFresh(data)) {
                v.setTextViewText(R.id.w_today_label, data.getString("cyd_today_label", "لوّن النهاردة"))
                v.setTextViewText(R.id.w_today_sub, data.getString("cyd_today_sub", ""))
                v.setImageViewBitmap(R.id.w_today_swatch, swatchBitmap(data.getInt("cyd_today_color", 0)))
            } else {
                v.setTextViewText(R.id.w_today_label, "يوم جديد")
                v.setTextViewText(R.id.w_today_sub, "افتح التطبيق ولوّن النهاردة")
                v.setImageViewBitmap(R.id.w_today_swatch, swatchBitmap(0))
            }
            v.setOnClickPendingIntent(R.id.widget_root, openAppIntent(context))
            mgr.updateAppWidget(id, v)
        }
    }
}

/// ٢) شبكة الشهر الحالي مصغرة بس (3x3): ٧ أعمدة × ٥ صفوف لأيام الشهر.
class MonthGridWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray, data: SharedPreferences) {
        for (id in ids) {
            val v = RemoteViews(context.packageName, R.layout.widget_month_grid)
            if (isFresh(data)) {
                v.setTextViewText(R.id.w_month_title, data.getString("cyd_month_title", "شبكة الشهر الحالي"))
                val cells = (data.getString("cyd_month_cells", "") ?: "")
                    .split(",").map { it.toIntOrNull() ?: 0 }
                v.setImageViewBitmap(
                    R.id.w_month_image,
                    monthBitmap(cells, data.getInt("cyd_month_today", 0))
                )
            } else {
                v.setTextViewText(R.id.w_month_title, "يوم جديد — افتح التطبيق")
                v.setImageViewBitmap(R.id.w_month_image, monthBitmap(emptyList(), 0))
            }
            v.setOnClickPendingIntent(R.id.widget_root, openAppIntent(context))
            mgr.updateAppWidget(id, v)
        }
    }

    private fun monthBitmap(cells: List<Int>, today: Int): Bitmap {
        val cols = 7
        val rows = 5
        val cell = 44
        val gap = 6
        val w = cols * cell + (cols - 1) * gap
        val h = rows * cell + (rows - 1) * gap
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        for (i in 0 until cols * rows) {
            val day = i + 1
            val x = (i % cols) * (cell + gap).toFloat()
            val y = (i / cols) * (cell + gap).toFloat()
            val rect = RectF(x, y, x + cell, y + cell)
            val color = cells.getOrElse(day - 1) { 0 }
            when {
                color == -1 -> {
                    // يوم غير موجود في الشهر.
                    paint.style = Paint.Style.FILL
                    paint.color = 0xFFF1F4F8.toInt()
                    canvas.drawRoundRect(rect, 8f, 8f, paint)
                }
                color == 0 -> {
                    paint.style = Paint.Style.STROKE
                    paint.strokeWidth = 2.5f
                    paint.color = 0xFFDBE2EC.toInt()
                    canvas.drawRoundRect(rect, 8f, 8f, paint)
                }
                else -> {
                    paint.style = Paint.Style.FILL
                    paint.color = color
                    canvas.drawRoundRect(rect, 8f, 8f, paint)
                }
            }
            if (day == today) {
                paint.style = Paint.Style.STROKE
                paint.strokeWidth = 4f
                paint.color = 0xFFEF7D00.toInt()
                canvas.drawRoundRect(rect, 8f, 8f, paint)
            }
        }
        return bmp
    }
}

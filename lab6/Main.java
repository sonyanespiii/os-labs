import java.util.*;

public class Main {
    // Удаление первого элемента со значением v (работает и для ArrayList, и для PriorityQueue)
    static void removeValue(Collection<Integer> c, int v) {
        Iterator<Integer> it = c.iterator();
        while (it.hasNext()) {
            if (it.next() == v) { it.remove(); break; }
        }
    }

    // Реализация 1: подсчёт. Медиана - элемент, перед которым в отсортированном виде ровно mid элементов
    static int median1(Collection<Integer> c) {
        int mid = c.size() / 2, med = 0;
        for (int x : c) {
            int less = 0, eq = 0;
            for (int y : c) {
                if (y < x) less++;
                else if (y == x) eq++;
            }
            if (less <= mid && mid < less + eq) { med = x; break; }
        }
        removeValue(c, med);
        return med;
    }

    // Реализация 2: копируем в массив, ищем k-й по порядку элемент методом quickselect
    static int median2(Collection<Integer> c) {
        int[] a = new int[c.size()];
        int n = 0;
        for (int x : c) a[n++] = x;
        int k = a.length / 2, lo = 0, hi = a.length - 1;
        while (lo < hi) {
            int p = a[(lo + hi) / 2], i = lo, j = hi;
            while (i <= j) {                       // разделяем массив относительно опорного p
                while (a[i] < p) i++;
                while (a[j] > p) j--;
                if (i <= j) { int t = a[i]; a[i] = a[j]; a[j] = t; i++; j--; }
            }
            if (k <= j) hi = j;                    // k-й элемент в левой части
            else if (k >= i) lo = i;               // k-й элемент в правой части
            else break;                            // k-й элемент уже на своём месте
        }
        int med = a[k];
        removeValue(c, med);
        return med;
    }

    public static void main(String[] args) {
        int[] sizes = {1001, 2001, 5001, 10001, 20001, 50001, 100001};
        String[] structs = {"ArrayList", "PriorityQueue"};
        int R = 30; // число повторов
        Random rnd = new Random(1);
        System.out.println("N\tструктура\tреализация\tсреднее время, мс\tмедиана");
        for (int n : sizes) {
            List<Integer> data = new ArrayList<>();
            for (int i = 0; i < n; i++) data.add(rnd.nextInt(n));
            for (int s = 0; s < 2; s++) {
                for (int alg = 1; alg <= 2; alg++) {
                    if (alg == 1 && n > 20001) continue; // O(N^2) на больших N слишком долго
                    long sum = 0;
                    int med = 0;
                    for (int r = -1; r < R; r++) { // r = -1 - прогревочный прогон, не учитывается
                        Collection<Integer> c = (s == 0) ? new ArrayList<>(data) : new PriorityQueue<>(data);
                        long start = System.nanoTime();
                        med = (alg == 1) ? median1(c) : median2(c);
                        long time = System.nanoTime() - start;
                        if (r >= 0) sum += time;
                    }
                    System.out.printf("%d\t%s\t%d\t%.2f\t%d%n", n, structs[s], alg, sum / (double) R / 1e6, med);
                }
            }
        }
    }
}
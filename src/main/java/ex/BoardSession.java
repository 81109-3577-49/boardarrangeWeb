package ex;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class BoardSession implements Serializable {
	private static final long serialVersionUID = 1L;

	public boolean isStart = true;
	public boolean err = false;
	public Integer nowDay = 1;
	public int maxDay = 1;
	public int[] roleNum = {1,1,1,1,1,2,1,2,3,1};
	public int castNum = 0;
	public String[] players = new String[21];
	public String[] filter = new String[21];
	public int[][] notfilter = new int[10][21];
	public boolean[] notfilterprint = new boolean[10];
	public int lackId = -1;
	public String[] states = new String[21];
	public String[] statesBefore = new String[21];
	public Integer[] statedays = new Integer[21];
	public String[] COs = new String[21];
	public Integer[] COdays = new Integer[21];
	public Integer[][] targets;
	public String[][] results;
	public boolean isNight = false;
	public String changeState = "";
	public boolean firstDivine = true;
	public boolean selfAttack = false;
	public boolean noAttack = false;
	public boolean lack = true;
	public boolean isContinue = false;
	public boolean notOver = false;
	public String[] outHide;
	public int selfId = -1;
	public String selfRole = " ";
	public String partnersHtml = "";
	public List<Integer> partners = new ArrayList<>();
	public String arrangeTotalHtml = "";
	public String fileContent = "-";

	public BoardSession() {
		for (int i = 0; i < 21; i++) {
			players[i] = String.valueOf(i + 1);
		}
		Arrays.fill(filter, " ");
		for (int[] row : notfilter) {
			Arrays.fill(row, 1);
		}
		Arrays.fill(states, "生存");
		Arrays.fill(statesBefore, "生存");
		Arrays.fill(statedays, Integer.valueOf(1));
		Arrays.fill(COs, " ");
		Arrays.fill(COdays, Integer.valueOf(1));
	}
}
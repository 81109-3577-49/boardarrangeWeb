package ex;

import java.util.List;

public class LinkResult {
	/** 占い師・霊能者・狩人CO視点の表1枚分 */
	public static class View {
		public final String role;
		public final String name;
		public final boolean hidden;
		public final String[][] data;
		public final boolean bankrupt;
		public final int maxAliveNon, maxAliveWolf, maxAliveFox, disition;

		public View(String role, String name, boolean hidden, String[][] data, boolean bankrupt,
				int maxAliveNon, int maxAliveWolf, int maxAliveFox, int disition) {
			this.role = role;
			this.name = name;
			this.hidden = hidden;
			this.data = data;
			this.bankrupt = bankrupt;
			this.maxAliveNon = maxAliveNon;
			this.maxAliveWolf = maxAliveWolf;
			this.maxAliveFox = maxAliveFox;
			this.disition = disition;
		}
	}

	public final String[][] data;
	public final boolean isBankruptcy;
	public final int minPretendNonVillagers;
	public final int maxHiddenNonVillagers;
	public final int maxAliveNonVillagers;
	public final int maxAliveWerewolves;
	public final int maxAliveFox;
	public final int maxAliveDisitionNonVillgers;
	public final List<View> views;

	public LinkResult(String[][] data, boolean isBankruptcy,
			int minPretend, int maxHidden, int maxAliveNon,
			int maxAliveWolf, int maxAliveFox, int maxAliveDisition,
			List<View> views) {
		this.data = data;
		this.isBankruptcy = isBankruptcy;
		this.minPretendNonVillagers = minPretend;
		this.maxHiddenNonVillagers = maxHidden;
		this.maxAliveNonVillagers = maxAliveNon;
		this.maxAliveWerewolves = maxAliveWolf;
		this.maxAliveFox = maxAliveFox;
		this.maxAliveDisitionNonVillgers = maxAliveDisition;
		this.views = views;
	}
}
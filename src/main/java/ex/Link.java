package ex;

public class Link {

	/** notOver 指定あり (JSPが使っている方) */
	public static LinkResult solve(String input, boolean notOver) {
		readData read = new readData(input, notOver);
		output output1 = new output(read);
		String[][] data = output1.arrangement();
		return finish(read, output1, data);
	}

	/** notOver 指定なし */
	public static LinkResult solve(String input) {
		readData read = new readData(input);
		output output1 = new output(read);
		String[][] data = output1.nonPrintArrangement();
		return finish(read, output1, data);
	}

	private static LinkResult finish(readData read, output output1, String[][] data) {
		output1.printStatus(data, output1.getTable());
		int minPretend = output1.minPretendNonVillagers(data);
		int maxHidden = output1.maxHiddenNonVillagers(data);
		int maxAliveNon = output1.maxAliveNonVillagers(data);
		int maxAliveWolf = output1.maxAliveWerewolves(data);
		int maxAliveFox = output1.maxAliveFox(data);
		int maxAliveDisition = output1.maxAliveDisitionNonVillgers(data);
		boolean bankrupt = false;
		if(output1.isBankruptcy(data)) {
			createTable create1 = read.getCreateTable();
			data = create1.initData();
			bankrupt = true;
		}
		return new LinkResult(data, bankrupt, minPretend, maxHidden,
				maxAliveNon, maxAliveWolf, maxAliveFox, maxAliveDisition,
				output1.getViews());
	}

	public static String getDataStr(String input) {
		readData read = new readData(input);
		output output1 = new output(read);
		String[][] data = output1.arrangement();
		output1.printStatus(data, output1.getTable());
		StringBuilder sb = new StringBuilder();
		for(int i = 0; i < data.length; i++) {
			for(int j = 0; j < data[i].length; j++) {
				sb.append(data[i][j]).append(",");
			}
			sb.append("\n");
		}
		return sb.toString();
	}
}
String getFirstThreeUpper(String text) {
  if (text.length < 3) {
    return text.toUpperCase(); // If less than 3 letters, return all in uppercase
  }
  return text.substring(0, 3).toUpperCase();
}